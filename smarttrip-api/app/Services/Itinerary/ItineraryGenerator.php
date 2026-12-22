<?php

namespace App\Services\Itinerary;

use App\Models\ItineraryDay;
use App\Models\ItineraryItem;
use App\Models\Place;
use App\Models\Trip;
use App\Services\Places\OpeningHours;
use Carbon\Carbon;
use Illuminate\Database\Query\Builder;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;
use RuntimeException;

/**
 * docs/prd design spec Section 7: K-Means (pembagian hari) -> Weighted
 * TOPSIS (ranking kandidat) -> DaySchedule (urutan dan jam per hari) ->
 * OpenRouteService (polyline asli per segmen). Orkestrator - matematika
 * murninya ada di kelas lain di namespace ini (semua deterministik,
 * testable sendiri).
 */
class ItineraryGenerator
{
    /**
     * "Melebihi cukup jauh" di langkah 6f tidak dikasih angka pasti oleh
     * PRD - 15% di atas estimasi kasar dipakai sebagai ambang "padat",
     * asumsi eksplisit.
     */
    private const OVERBUDGET_THRESHOLD = 1.15;

    /**
     * Recommended places this close to a day's centre come first (still in
     * TOPSIS order), so the user's weights pick the places without the day
     * zigzagging across the island.
     */
    private const NEARBY_KM = 8.0;

    /** Lunch and one more eatery; the rest of the day is for sights. */
    private const MAX_CULINARY_PER_DAY = 2;

    /**
     * A day covering lunch without an eatery that fits keeps this hour free
     * for a meal, spent wherever the day is at the time. It is not saved:
     * the same rule puts it back when a saved day is read.
     */
    public const LUNCH_ROOM = 'lunch_room';

    private const LUNCH_MINUTES = 60;

    public function __construct(private readonly OpenRouteServiceClient $routesClient) {}

    /**
     * Opening hours: a recommended place is only used when the day's
     * schedule (DaySchedule) reaches it inside its hours, a wishlist place on
     * its closed day moves to another trip day it is open, and one closed on
     * every trip day is left out and reported in closed_wishlist_places. A
     * wishlist place whose hours the day cannot meet moves on like one that
     * does not fit. Unknown hours count as open. When the daily hours cover
     * midday, one culinary stop is kept for lunch.
     *
     * @return array{days: array<int, array{day: ItineraryDay, tidak_muat: bool, padat: bool}>, dropped_wishlist_places: array<int, string>, closed_wishlist_places: array<int, string>}
     */
    public function generate(Trip $trip): array
    {
        if (! $trip->interestCategories()->exists()) {
            throw new RuntimeException('Trip belum punya minat/bobot kriteria - panggil /weights dulu.');
        }

        $settings = $this->settingsQuery($trip)->first();
        $trip->syncDays();
        $dayRows = $trip->days()->with(['startPlace', 'endPlace'])->orderBy('day_number')->get()->values();
        $starts = $dayRows->map(fn (ItineraryDay $day) => $day->startPoint())->all();
        $ends = $dayRows->map(fn (ItineraryDay $day) => $day->endPoint())->all();

        if (in_array(null, $starts, true)) {
            throw new RuntimeException('Trip belum punya hotel/titik awal - panggil /hotel dulu.');
        }

        // Candidates are scored against the middle of the days' start points
        // (the hotel, or several on a trip that moves); each day then fills
        // its slots near its own start and end.
        $start = $starts[0];
        $reference = KMeans::centroid($starts);
        [$startMinute, $endMinute] = DaySchedule::dayWindow($trip);
        $tripCategoryIds = $trip->interestCategories()->pluck('categories.categories_id')->all();

        $wishlistStops = $this->normalizedWishlist($trip);

        [$candidatePool, $wishlistCosts] = $this->scoredCandidatePool($trip, $wishlistStops, $tripCategoryIds, $reference);

        $dayBuckets = $this->assignBucketsToDays($this->clusterIntoDays($trip->num_days, $wishlistStops), $starts, $ends);

        // ISO weekday of every trip day (day 1 is start_date).
        $weekdays = [];
        for ($dayIndex = 0; $dayIndex < count($dayBuckets); $dayIndex++) {
            $weekdays[$dayIndex] = Carbon::parse($trip->start_date)->addDays($dayIndex)->dayOfWeekIso;
        }

        $closedLabels = [];
        $dayBuckets = $this->moveOffClosedDays($dayBuckets, $weekdays, $start, $closedLabels);

        $usedPlaceIds = $wishlistStops->pluck('places_id')->filter()->flip();
        $droppedLabels = [];

        $days = [];
        $dayCount = count($dayBuckets);
        $leftOver = [];

        // Pass 1, the wishlist only: every must-visit place gets a day before
        // any recommendation takes up time. Indexed loop, not foreach: the
        // overflow below writes to later days of $dayBuckets.
        for ($dayNumber = 0; $dayNumber < $dayCount; $dayNumber++) {
            $bucket = $dayBuckets[$dayNumber];
            $days[$dayNumber] = [
                'clock' => [$weekdays[$dayNumber], $startMinute, $endMinute],
                'centroid' => $bucket['centroid'] ?? $this->midpoint($starts[$dayNumber], $ends[$dayNumber]),
                'tidak_muat' => false,
            ];

            [$stops, $overflow] = $this->fitWithinBudget($bucket['stops'], $starts[$dayNumber], $ends[$dayNumber], $days[$dayNumber]['clock'], $days[$dayNumber]['centroid']);
            $days[$dayNumber]['stops'] = $stops;

            // An overflowing stop goes to the next day it is open on; from the
            // last day it gets one more try below on any day with time left.
            foreach ($overflow as $item) {
                $nextOpenDay = null;
                for ($laterDay = $dayNumber + 1; $laterDay < $dayCount; $laterDay++) {
                    if (! in_array($weekdays[$laterDay], $item['closed_weekdays'], true)) {
                        $nextOpenDay = $laterDay;
                        break;
                    }
                }

                if ($nextOpenDay !== null) {
                    $dayBuckets[$nextOpenDay]['stops'][] = $item;
                } else {
                    $leftOver[] = [$item, $dayNumber];
                }
            }
        }

        // A stop still without a day goes to any earlier day where it fits,
        // nearest day centre first. Only when none fits is it dropped and its
        // day flagged "tidak muat" (docs/prd design spec Section 7 langkah 6b).
        foreach ($leftOver as [$item, $fromDay]) {
            $placed = false;
            $byDistance = collect(array_keys($days))
                ->sortBy(fn ($dayNumber) => Haversine::km($days[$dayNumber]['centroid']['lat'], $days[$dayNumber]['centroid']['lng'], $item['lat'], $item['lng']));
            // A day with time left for lunch first; a must-visit place beats the lunch hour.
            foreach ([true, false] as $keepLunchRoom) {
                foreach ($byDistance as $dayNumber) {
                    if ($placed || in_array($weekdays[$dayNumber], $item['closed_weekdays'], true)) {
                        continue;
                    }
                    $projected = [...$days[$dayNumber]['stops'], $item];
                    $plan = $keepLunchRoom
                        ? $this->planWithLunchRoom($projected, $starts[$dayNumber], $ends[$dayNumber], $days[$dayNumber]['clock'])
                        : $this->plan($projected, $starts[$dayNumber], $ends[$dayNumber], $days[$dayNumber]['clock']);
                    if ($plan['feasible']) {
                        $days[$dayNumber]['stops'] = $projected;
                        $placed = true;
                    }
                }
            }

            if (! $placed) {
                $days[$fromDay]['tidak_muat'] = true;
                $droppedLabels[] = $item['label'];
            }
        }

        // budget_total caps the entry costs of the stops. Wishlist places are
        // the user's own picks and always stay; recommendations only use what
        // is left after the wishlist places that made it into a day.
        $remainingBudget = (int) $trip->budget_total;
        foreach ($days as $day) {
            foreach ($day['stops'] as $stop) {
                if ($stop['places_id'] !== null) {
                    $remainingBudget -= $wishlistCosts[$stop['places_id']] ?? 0;
                }
            }
        }

        // Pass 2: recommendations fill the time the wishlist left. Each day
        // gets an equal share of the budget still left, so day 1 cannot use
        // it all; what a day does not spend goes on to the next days.
        foreach ($days as $dayNumber => $day) {
            $share = intdiv(max(0, $remainingBudget), $dayCount - $dayNumber);
            $dayBudget = $share;
            $openCandidates = $candidatePool->reject(fn ($candidate) => in_array($weekdays[$dayNumber], $candidate['closed_weekdays'], true));
            $stops = $this->fillEmptySlots($day['stops'], $day['centroid'], $starts[$dayNumber], $ends[$dayNumber], $day['clock'], $openCandidates, $usedPlaceIds, $dayBudget);
            $remainingBudget -= $share - $dayBudget;
            $days[$dayNumber]['stops'] = $stops;

            // US4 acceptance criteria: pool kandidat tidak cukup (hari
            // berakhir kosong sama sekali) juga diperlakukan sebagai
            // "tidak muat", bukan cuma kasus overflow di atas.
            if ($stops === []) {
                $days[$dayNumber]['tidak_muat'] = true;
            }
        }

        // Roads are fetched before the transaction, so it is not held open
        // while OpenRouteService answers; a failure still writes nothing.
        $routed = [];
        foreach ($days as $dayNumber => $day) {
            $routed[$dayNumber] = $this->orderDay($day, $starts[$dayNumber], $ends[$dayNumber]);
        }
        $routes = $this->routesClient->computeRoutes(array_filter(array_map(fn (array $day) => $day['waypoints'], $routed)));
        foreach ($routed as $dayNumber => $day) {
            $legs = $routes[$dayNumber] ?? [];
            if ($legs instanceof RuntimeException) {
                throw $legs;
            }
            $routed[$dayNumber]['legs'] = $legs;
        }

        // The day rows stay: they hold where each day starts and ends.
        return DB::transaction(function () use ($trip, $settings, $days, $dayRows, $routed, $droppedLabels, $closedLabels) {
            // Two generates of one trip at once would both delete the old
            // stops and both write new ones; the second waits for the first.
            // An edit saved while the roads were fetched makes this plan stale.
            if ($this->settingsQuery($trip)->lockForUpdate()->first() != $settings) {
                throw new RuntimeException('Trip diubah saat itinerary sedang disusun. Buat itinerary sekali lagi.');
            }

            $result = [];

            foreach ($days as $dayNumber => $day) {
                $result[] = $this->persistDay($trip, $dayRows[$dayNumber], $day['tidak_muat'], $routed[$dayNumber]);
            }

            return ['days' => $result, 'dropped_wishlist_places' => $droppedLabels, 'closed_wishlist_places' => $closedLabels];
        });
    }

    /**
     * The trip fields an itinerary is built on, straight from the database;
     * TripController::update clears the itinerary when one of them changes.
     */
    private function settingsQuery(Trip $trip): Builder
    {
        return Trip::whereKey($trip->trips_id)->toBase()->select(['num_days', 'budget_total', 'start_date', 'daily_start_time', 'daily_end_time']);
    }

    /**
     * @return Collection<int, array{wishlist_id: int, places_id: ?int, lat: float, lng: float, visit_minutes: int, source: string, label: string, topsis_score: ?float}>
     */
    private function normalizedWishlist(Trip $trip): Collection
    {
        // Wishlist yang tempatnya sudah di-soft-delete admin tidak ikut
        // digenerate (hilang dari rekomendasi), tapi barisnya tetap ada.
        return $trip->wishlistPlaces()->with('place')->get()
            ->reject(fn ($item) => $item->places_id !== null && $item->place->trashed())
            ->values()
            ->map(function ($item) {
                if ($item->places_id !== null) {
                    return [
                        'wishlist_id' => $item->trip_wishlist_places_id,
                        'places_id' => $item->places_id,
                        'lat' => (float) $item->place->lat,
                        'lng' => (float) $item->place->lng,
                        'visit_minutes' => (int) ($item->place->estimated_visit_minutes ?? 60),
                        'source' => 'wishlist',
                        'label' => $item->place->name,
                        'topsis_score' => null,
                        'closed_weekdays' => OpeningHours::closedWeekdays($item->place->opening_hours),
                        'opening_hours' => $item->place->opening_hours,
                        'type' => $item->place->type,
                    ];
                }

                return [
                    'wishlist_id' => $item->trip_wishlist_places_id,
                    'places_id' => null,
                    'lat' => (float) $item->custom_lat,
                    'lng' => (float) $item->custom_lng,
                    'visit_minutes' => (int) $item->custom_visit_minutes,
                    'source' => 'wishlist',
                    'label' => $item->custom_name,
                    'topsis_score' => null,
                    'closed_weekdays' => [],
                    'opening_hours' => null,
                    'type' => null,
                ];
            });
    }

    /**
     * Langkah 5: matriks TOPSIS buat kandidat attraction/culinary di luar
     * wishlist (wishlist sudah pasti masuk, tidak perlu direkomendasikan).
     *
     * @return array{0: Collection<int, array{places_id: int, lat: float, lng: float, visit_minutes: int, cost: int, topsis_score: float}>, 1: array<int, int>} the pool and each wishlist place's estimated cost
     */
    private function scoredCandidatePool(Trip $trip, Collection $wishlistStops, array $tripCategoryIds, array $reference): array
    {
        $excludedIds = $wishlistStops->pluck('places_id')->filter()->all();

        $places = Place::query()
            ->whereIn('type', ['attraction', 'culinary'])
            ->when($excludedIds !== [], fn ($placeQuery) => $placeQuery->whereNotIn('places_id', $excludedIds))
            ->with('categories')
            ->withAvg('reviews', 'rating')
            ->withCount('reviews')
            ->get();

        $costEstimator = PlaceCostEstimator::forStops();
        $wishlistCosts = $excludedIds === []
            ? []
            : Place::whereIn('places_id', $excludedIds)->get()
                ->mapWithKeys(fn (Place $place) => [$place->places_id => $costEstimator->estimate($place)])->all();

        if ($places->isEmpty()) {
            return [collect(), $wishlistCosts];
        }
        $ratingEstimator = new PlaceRatingEstimator($places);

        $matrix = [];
        foreach ($places as $place) {
            $matrix[$place->places_id] = [
                'kategori' => JaccardSimilarity::of($tripCategoryIds, $place->categories->pluck('categories_id')->all()),
                'jarak' => Haversine::km($reference['lat'], $reference['lng'], (float) $place->lat, (float) $place->lng),
                'anggaran' => $costEstimator->estimate($place),
                'rating' => $ratingEstimator->estimate($place),
            ];
        }

        $scores = Topsis::rank($matrix, $trip->topsisWeights(), Topsis::PLACE_IS_BENEFIT);

        $pool = $places->map(fn (Place $place) => [
            'places_id' => $place->places_id,
            'lat' => (float) $place->lat,
            'lng' => (float) $place->lng,
            'visit_minutes' => (int) ($place->estimated_visit_minutes ?? 60),
            'cost' => $matrix[$place->places_id]['anggaran'],
            'label' => $place->name,
            'topsis_score' => $scores[$place->places_id],
            'closed_weekdays' => OpeningHours::closedWeekdays($place->opening_hours),
            'opening_hours' => $place->opening_hours,
            'type' => $place->type,
        ])->sortByDesc('topsis_score')->values();

        return [$pool, $wishlistCosts];
    }

    /**
     * Gives each wishlist cluster to the day whose start and end lie closest
     * to it, so a day spent at another hotel gets the places near that hotel.
     * When every day starts and ends at the same place this keeps the order.
     *
     * @param  array<int, array{lat: float, lng: float}>  $starts
     * @param  array<int, array{lat: float, lng: float}>  $ends
     */
    private function assignBucketsToDays(array $buckets, array $starts, array $ends): array
    {
        $anchors = [];
        foreach ($starts as $dayIndex => $start) {
            $anchors[$dayIndex] = $this->midpoint($start, $ends[$dayIndex]);
        }

        $distinct = collect($anchors)->map(fn ($anchor) => round($anchor['lat'], 5).','.round($anchor['lng'], 5))->unique();
        if ($distinct->count() <= 1) {
            return $buckets;
        }

        $pairs = [];
        foreach ($buckets as $bucketIndex => $bucket) {
            if ($bucket['centroid'] === null) {
                continue;
            }
            foreach ($anchors as $dayIndex => $anchor) {
                $pairs[] = [Haversine::km($anchor['lat'], $anchor['lng'], $bucket['centroid']['lat'], $bucket['centroid']['lng']), $bucketIndex, $dayIndex];
            }
        }
        usort($pairs, fn ($left, $right) => $left[0] <=> $right[0]);

        $assigned = [];
        $takenBuckets = [];
        foreach ($pairs as [, $bucketIndex, $dayIndex]) {
            if (isset($assigned[$dayIndex]) || isset($takenBuckets[$bucketIndex])) {
                continue;
            }
            $assigned[$dayIndex] = $buckets[$bucketIndex];
            $takenBuckets[$bucketIndex] = true;
        }

        $empty = ['stops' => [], 'centroid' => null];
        $result = [];
        foreach (array_keys($anchors) as $dayIndex) {
            $result[$dayIndex] = $assigned[$dayIndex] ?? $empty;
        }

        return $result;
    }

    /**
     * @return array{lat: float, lng: float}
     */
    private function midpoint(array $start, array $end): array
    {
        return ['lat' => ($start['lat'] + $end['lat']) / 2, 'lng' => ($start['lng'] + $end['lng']) / 2];
    }

    /**
     * Langkah 6a: K-Means atas koordinat wishlist, k = num_days.
     *
     * @return array<int, array{stops: array<int, array<string, mixed>>, centroid: array{lat: float, lng: float}|null}>
     */
    private function clusterIntoDays(int $numDays, Collection $wishlistStops): array
    {
        $buckets = [];
        for ($dayIndex = 0; $dayIndex < $numDays; $dayIndex++) {
            $buckets[$dayIndex] = ['stops' => [], 'centroid' => null];
        }

        if ($wishlistStops->isEmpty()) {
            return $buckets;
        }

        $points = $wishlistStops->map(fn ($stop) => ['lat' => $stop['lat'], 'lng' => $stop['lng']])->values()->all();
        $assignments = KMeans::cluster($points, $numDays);

        $byCluster = [];
        foreach ($wishlistStops->values()->all() as $index => $stop) {
            $byCluster[$assignments[$index]][] = $stop;
        }

        $dayNumber = 0;
        foreach ($byCluster as $stops) {
            $buckets[$dayNumber]['stops'] = $stops;
            $buckets[$dayNumber]['centroid'] = KMeans::centroid(array_map(
                fn ($stop) => ['lat' => $stop['lat'], 'lng' => $stop['lng']],
                $stops
            ));
            $dayNumber++;
        }

        return $buckets;
    }

    /**
     * Opening hours, tingkat 1: a wishlist stop clustered onto a day it is
     * closed moves to the open trip day whose centroid is nearest; with no
     * open trip day it is left out and its label added to $closedLabels.
     * Centroids are recomputed for the days that changed.
     *
     * @param  array<int, int>  $weekdays  ISO weekday per day index
     * @param  array<int, string>  $closedLabels
     */
    private function moveOffClosedDays(array $buckets, array $weekdays, array $start, array &$closedLabels): array
    {
        $changed = [];

        foreach ($buckets as $dayIndex => $bucket) {
            foreach ($bucket['stops'] as $stopIndex => $stop) {
                if (! in_array($weekdays[$dayIndex], $stop['closed_weekdays'], true)) {
                    continue;
                }

                unset($buckets[$dayIndex]['stops'][$stopIndex]);
                $changed[$dayIndex] = true;

                $target = null;
                $targetDistance = INF;
                foreach ($buckets as $otherIndex => $other) {
                    if ($otherIndex === $dayIndex || in_array($weekdays[$otherIndex], $stop['closed_weekdays'], true)) {
                        continue;
                    }
                    $reference = $other['centroid'] ?? $start;
                    $distance = Haversine::km($reference['lat'], $reference['lng'], $stop['lat'], $stop['lng']);
                    if ($distance < $targetDistance) {
                        [$target, $targetDistance] = [$otherIndex, $distance];
                    }
                }

                if ($target === null) {
                    $closedLabels[] = $stop['label'];

                    continue;
                }

                $buckets[$target]['stops'][] = $stop;
                $changed[$target] = true;
            }
        }

        foreach (array_keys($changed) as $dayIndex) {
            $stops = array_values($buckets[$dayIndex]['stops']);
            $buckets[$dayIndex]['stops'] = $stops;
            $buckets[$dayIndex]['centroid'] = $stops === [] ? null : KMeans::centroid(array_map(
                fn ($stop) => ['lat' => $stop['lat'], 'lng' => $stop['lng']],
                $stops
            ));
        }

        return $buckets;
    }

    /**
     * Langkah 6b: while the day's schedule does not work, move a stop out: the
     * one whose hours cannot be met, else the one farthest from the centroid.
     * Time for lunch counts as part of the day.
     *
     * @param  array{0: int, 1: int, 2: int}  $clock  ISO weekday, start and end minute of the day
     * @return array{0: array<int, array<string, mixed>>, 1: array<int, array<string, mixed>>} [stops tersisa, stops yang di-overflow]
     */
    private function fitWithinBudget(array $stops, array $start, array $end, array $clock, ?array $centroid): array
    {
        $overflow = [];

        while ($stops !== []) {
            $plan = $this->planWithLunchRoom($stops, $start, $end, $clock);
            if ($plan['feasible']) {
                break;
            }

            if ($plan['failed'] !== null) {
                $overflow[] = $stops[$plan['failed']];
                unset($stops[$plan['failed']]);
                $stops = array_values($stops);

                continue;
            }

            $reference = $centroid ?? $start;
            usort($stops, fn ($left, $right) => Haversine::km($reference['lat'], $reference['lng'], $left['lat'], $left['lng'])
                <=> Haversine::km($reference['lat'], $reference['lng'], $right['lat'], $right['lng']));
            $overflow[] = array_pop($stops);
        }

        return [$stops, $overflow];
    }

    /**
     * Lunch first (a culinary stop already in the day, else the best fitting
     * culinary recommendation, else a free hour), then recommendations in
     * TOPSIS order, nearby first, at most MAX_CULINARY_PER_DAY eateries, as
     * long as the schedule still works and the budget allows.
     */
    private function fillEmptySlots(array $stops, ?array $centroid, array $start, array $end, array $clock, Collection $candidatePool, Collection $usedPlaceIds, int &$remainingBudget): array
    {
        $reference = $centroid ?? $start;

        // partition() keeps the pool's TOPSIS order inside each half.
        [$nearby, $farther] = $candidatePool
            ->filter(fn ($candidate) => ! $usedPlaceIds->has($candidate['places_id']))
            ->partition(fn ($candidate) => Haversine::km($reference['lat'], $reference['lng'], $candidate['lat'], $candidate['lng']) <= self::NEARBY_KM);
        $candidates = $nearby->concat($farther);

        $stops = $this->withLunch($stops, $start, $end, $clock);
        if ($this->coversLunch($clock) && ! collect($stops)->contains('lunch', true)) {
            foreach ($candidates->where('type', 'culinary') as $candidate) {
                if ($this->tryAdd($stops, $candidate + ['lunch' => true], $start, $end, $clock, $usedPlaceIds, $remainingBudget)) {
                    break;
                }
            }
        }

        $stops = $this->withLunchRoomIfFits($stops, $start, $end, $clock);

        foreach ($candidates as $candidate) {
            if ($candidate['type'] === 'culinary' && $this->culinaryCount($stops) >= self::MAX_CULINARY_PER_DAY) {
                continue;
            }
            // A higher-ranked place may not fit while a lower-ranked one
            // still does, so keep looking instead of stopping here.
            $this->tryAdd($stops, $candidate, $start, $end, $clock, $usedPlaceIds, $remainingBudget);
        }

        unset($stops[self::LUNCH_ROOM]);

        return array_values($stops);
    }

    private function culinaryCount(array $stops): int
    {
        return count(array_filter($stops, fn ($stop) => ($stop['type'] ?? null) === 'culinary'));
    }

    private static function lunchRoom(): array
    {
        return ['lat' => null, 'lng' => null, 'visit_minutes' => self::LUNCH_MINUTES, 'opening_hours' => null, 'lunch' => true];
    }

    /**
     * Adds a free lunch hour when the day covers lunch, no stop in it is
     * lunch, and the day still plans on time with it.
     */
    private function withLunchRoomIfFits(array $stops, array $start, array $end, array $clock): array
    {
        if (! $this->coversLunch($clock) || collect($stops)->contains('lunch', true)) {
            return $stops;
        }

        $withRoom = $stops + [self::LUNCH_ROOM => self::lunchRoom()];

        return $this->plan($withRoom, $start, $end, $clock)['feasible'] ? $withRoom : $stops;
    }

    /**
     * Plans the day with a free lunch hour when no stop in it can be lunch.
     * When the lunch hour itself cannot be placed (a visit runs through
     * midday), the day is planned without it.
     */
    private function planWithLunchRoom(array $stops, array $start, array $end, array $clock): array
    {
        $stops = $this->withLunch($stops, $start, $end, $clock);
        if (! $this->coversLunch($clock) || collect($stops)->contains('lunch', true)) {
            return $this->plan($stops, $start, $end, $clock);
        }

        $plan = $this->plan($stops + [self::LUNCH_ROOM => self::lunchRoom()], $start, $end, $clock);

        return $plan['failed'] === self::LUNCH_ROOM ? $this->plan($stops, $start, $end, $clock) : $plan;
    }

    private function tryAdd(array &$stops, array $candidate, array $start, array $end, array $clock, Collection $usedPlaceIds, int &$remainingBudget): bool
    {
        if ($usedPlaceIds->has($candidate['places_id']) || $candidate['cost'] > max(0, $remainingBudget)) {
            return false;
        }

        $projected = [...$stops, array_merge($candidate, ['wishlist_id' => null, 'source' => 'recommended'])];
        if (! $this->plan($projected, $start, $end, $clock)['feasible']) {
            return false;
        }

        $stops = $projected;
        $usedPlaceIds[$candidate['places_id']] = true;
        $remainingBudget -= $candidate['cost'];

        return true;
    }

    /**
     * @param  array{0: int, 1: int, 2: int}  $clock
     */
    private function coversLunch(array $clock): bool
    {
        return $clock[1] <= DaySchedule::LUNCH_UNTIL && $clock[2] >= DaySchedule::LUNCH_FROM + self::LUNCH_MINUTES;
    }

    /**
     * Marks the first culinary stop the schedule can reach at lunch time as
     * the lunch stop. Stops are keyed 0..n-1 or by any key.
     *
     * @param  array{0: int, 1: int, 2: int}  $clock
     */
    private function withLunch(array $stops, array $start, array $end, array $clock): array
    {
        foreach ($stops as $key => $stop) {
            unset($stops[$key]['lunch']);
        }
        if (! $this->coversLunch($clock)) {
            return $stops;
        }

        foreach ($stops as $key => $stop) {
            if (($stop['type'] ?? null) !== 'culinary') {
                continue;
            }
            $stops[$key]['lunch'] = true;
            if ($this->plan($stops, $start, $end, $clock)['feasible']) {
                return $stops;
            }
            unset($stops[$key]['lunch']);
        }

        return $stops;
    }

    /**
     * @param  array{0: int, 1: int, 2: int}  $clock
     */
    private function plan(array $stops, array $start, array $end, array $clock): array
    {
        return DaySchedule::plan($start, $end, $stops, $clock[0], $clock[1], $clock[2]);
    }

    /**
     * F0010 (Swap, docs/prd design spec Section 7 langkah 7): urutan
     * (DaySchedule) dihitung ulang untuk SATU hari itu saja, polyline_to_here di-refresh
     * buat stop yang urutannya berubah - hari lain sama sekali tidak
     * disentuh. Tidak membuat/menghapus baris itinerary_items - places_id/
     * topsis_score/source item yang di-swap sudah diset oleh caller
     * sebelum method ini dipanggil, di sini cuma urutan + polyline.
     *
     * @return array{padat: bool}
     */
    public function resequenceDay(Trip $trip, ItineraryDay $day): array
    {
        $sequence = $this->sequence($trip, $day);

        return $this->applySequence($trip, $day, $sequence, $sequence['waypoints'] === [] ? [] : $this->routesClient->computeRoute($sequence['waypoints']));
    }

    /**
     * resequenceDay for several days, their routes asked for together (a
     * new hotel or start point). A day whose route fails keeps its order and
     * loses its roads, which start at the old point; the app then draws
     * straight lines.
     *
     * @param  Collection<int, ItineraryDay>  $days
     */
    public function resequenceDays(Trip $trip, Collection $days): void
    {
        $sequences = $days->mapWithKeys(fn (ItineraryDay $day) => [$day->itinerary_days_id => $this->sequence($trip, $day)])->all();
        $routes = $this->routesClient->computeRoutes(array_filter(array_map(fn (array $sequence) => $sequence['waypoints'], $sequences)));

        foreach ($days as $day) {
            $legs = $routes[$day->itinerary_days_id] ?? [];
            if ($legs instanceof RuntimeException) {
                $day->update(['polyline_to_end' => null]);
                $day->items()->update(['polyline_to_here' => null]);

                continue;
            }
            $this->applySequence($trip, $day, $sequences[$day->itinerary_days_id], $legs);
        }
    }

    /**
     * @return array{items: Collection<int, ItineraryItem>, order: array<int, int>, waypoints: array<int, array{lat: float, lng: float}>, wait_minutes: int, busy_minutes: int}
     */
    private function sequence(Trip $trip, ItineraryDay $day): array
    {
        $day->loadMissing(['startPlace', 'endPlace']);
        $start = $day->startPoint();
        $end = $day->endPoint();
        $items = $day->items()->with('place')->orderBy('visit_order')->get();

        $keyed = $this->scheduleStops($items);
        $schedule = $this->savedDaySchedule($trip, $day, $items);
        $order = $schedule === null ? [] : self::placeKeys(array_flip($schedule['plan']['order']));
        $waitMinutes = $schedule['plan']['wait_minutes'] ?? 0;
        $busyMinutes = $schedule === null ? 0 : array_sum(array_column($schedule['stops'], 'visit_minutes'));

        $waypoints = $order === [] ? [] : array_merge([$start], array_map(fn ($key) => $keyed[$key], $order), [$end]);

        return ['items' => $items, 'order' => $order, 'waypoints' => $waypoints, 'wait_minutes' => $waitMinutes, 'busy_minutes' => $busyMinutes];
    }

    /**
     * @return array{padat: bool}
     */
    private function applySequence(Trip $trip, ItineraryDay $day, array $sequence, array $legs): array
    {
        ['items' => $items, 'order' => $order, 'wait_minutes' => $waitMinutes, 'busy_minutes' => $busyMinutes] = $sequence;
        $day->update(['polyline_to_end' => $legs[count($order)]['polyline'] ?? null]);

        $visitMinutesByItem = $items->keyBy('itinerary_items_id');

        foreach ($order as $position => $itemId) {
            $visitMinutesByItem[$itemId]->update([
                'visit_order' => $position + 1,
                'polyline_to_here' => $legs[$position]['polyline'] ?? null,
            ]);
        }

        return ['padat' => $this->isPadat($trip, $legs, $busyMinutes, count($order), $waitMinutes)];
    }

    /**
     * The clock of a saved day, worked out again from its stops in visit
     * order, exactly as generate and swap ordered them: the app shows these
     * times, so nothing extra is stored. Null without a start point or stops.
     *
     * @param  Collection<int, ItineraryItem>  $items  the day's items in visit order, place loaded
     * @return array{stops: array<int, array<string, mixed>>, plan: array<string, mixed>}|null keyed by item id
     */
    public function savedDaySchedule(Trip $trip, ItineraryDay $day, Collection $items): ?array
    {
        $start = $day->startPoint();
        if ($items->isEmpty() || $start === null) {
            return null;
        }

        [$startMinute, $endMinute] = DaySchedule::dayWindow($trip);
        $clock = [Carbon::parse($trip->start_date)->addDays($day->day_number - 1)->dayOfWeekIso, $startMinute, $endMinute];

        return $this->settledPlan($this->scheduleStops($items), $start, $day->endPoint(), $clock);
    }

    /**
     * @param  Collection<int, ItineraryItem>  $items
     */
    private function scheduleStops(Collection $items): array
    {
        return $items->mapWithKeys(fn (ItineraryItem $item) => [
            $item->itinerary_items_id => [
                ...$item->coordinates(),
                'visit_minutes' => $item->visitMinutes(),
                'opening_hours' => $item->place?->opening_hours,
                'type' => $item->place?->type,
            ],
        ])->all();
    }

    /**
     * Picks lunch over the stops in their given order (else a free lunch
     * hour, LUNCH_ROOM, when it fits) and plans the day, again over the
     * planned order until it no longer changes. Saving that order makes
     * reading it back (savedDaySchedule) give the same clock.
     *
     * @return array{stops: array<int|string, array<string, mixed>>, plan: array<string, mixed>} stops keyed as given, in planned order, LUNCH_ROOM included
     */
    private function settledPlan(array $stops, array $start, array $end, array $clock): array
    {
        $plan = [];
        for ($round = 0; $round < 4; $round++) {
            unset($stops[self::LUNCH_ROOM]);
            $stops = $this->withLunch($stops, $start, $end, $clock);
            if ($stops !== []) {
                $stops = $this->withLunchRoomIfFits($stops, $start, $end, $clock);
            }

            $plan = $this->plan($stops, $start, $end, $clock);
            $ordered = array_replace(array_flip($plan['order']), $stops);
            $settled = self::placeKeys($ordered) === self::placeKeys($stops);
            $stops = $ordered;
            if ($settled) {
                break;
            }
        }

        return ['stops' => $stops, 'plan' => $plan];
    }

    /**
     * The keys of the real stops, the free lunch hour left out.
     *
     * @return array<int, int|string>
     */
    public static function placeKeys(array $keyed): array
    {
        return array_values(array_filter(array_keys($keyed), fn ($key) => $key !== self::LUNCH_ROOM));
    }

    /**
     * The day's stops in visiting order and the waypoints to route them
     * (none for a day without stops).
     *
     * @return array{stops: array<int, array<string, mixed>>, waypoints: array<int, array{lat: float, lng: float}>, wait_minutes: int, busy_minutes: int}
     */
    private function orderDay(array $day, array $start, array $end): array
    {
        ['stops' => $settled, 'plan' => $plan] = $this->settledPlan($day['stops'], $start, $end, $day['clock']);
        $busyMinutes = array_sum(array_column($settled, 'visit_minutes'));
        unset($settled[self::LUNCH_ROOM]);
        $orderedStops = array_values($settled);

        $waypoints = $orderedStops === [] ? [] : array_merge([$start], array_map(fn ($stop) => ['lat' => $stop['lat'], 'lng' => $stop['lng']], $orderedStops), [$end]);

        return ['stops' => $orderedStops, 'waypoints' => $waypoints, 'wait_minutes' => $plan['wait_minutes'], 'busy_minutes' => $busyMinutes];
    }

    private function persistDay(Trip $trip, ItineraryDay $itineraryDay, bool $tidakMuat, array $routed): array
    {
        ['stops' => $orderedStops, 'legs' => $legs] = $routed;

        $itineraryDay->items()->delete();
        $itineraryDay->update(['polyline_to_end' => $legs[count($orderedStops)]['polyline'] ?? null]);

        $items = [];
        foreach ($orderedStops as $position => $stop) {
            $items[] = ItineraryItem::create([
                'itinerary_days_id' => $itineraryDay->itinerary_days_id,
                'places_id' => $stop['places_id'],
                'visit_order' => $position + 1,
                'topsis_score' => $stop['topsis_score'],
                'source' => $stop['source'],
                'polyline_to_here' => $legs[$position]['polyline'] ?? null,
                ...($stop['places_id'] === null ? [
                    'custom_name' => $stop['label'],
                    'custom_lat' => $stop['lat'],
                    'custom_lng' => $stop['lng'],
                    'custom_visit_minutes' => $stop['visit_minutes'],
                ] : []),
            ]);
        }

        return [
            'day' => $itineraryDay->setRelation('items', collect($items)),
            'tidak_muat' => $tidakMuat,
            'padat' => $this->isPadat($trip, $legs, $routed['busy_minutes'], count($orderedStops), $routed['wait_minutes']),
        ];
    }

    /**
     * Langkah 6f: the day is "padat" when the real road time from
     * OpenRouteService, the visits (a free lunch hour included), the gaps
     * between them and the waits for places to open run well past the daily
     * hours. Unknown without a route.
     */
    private function isPadat(Trip $trip, array $legs, int $visitMinutes, int $stopCount, int $waitMinutes): bool
    {
        if ($legs === []) {
            return false;
        }

        $dayMinutes = array_sum(array_column($legs, 'duration_seconds')) / 60
            + $visitMinutes
            + max(0, $stopCount - 1) * DaySchedule::GAP_MINUTES
            + $waitMinutes;

        [$startMinute, $endMinute] = DaySchedule::dayWindow($trip);

        return $dayMinutes > max(0, $endMinute - $startMinute) * self::OVERBUDGET_THRESHOLD;
    }
}
