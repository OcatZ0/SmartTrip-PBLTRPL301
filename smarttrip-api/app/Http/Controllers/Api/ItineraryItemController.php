<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\ItineraryItem;
use App\Models\Place;
use App\Models\PlaceReview;
use App\Models\Trip;
use App\Services\Itinerary\ItineraryGenerator;
use App\Services\Itinerary\SwapCandidateFinder;
use App\Services\Places\OpeningHours;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;
use Illuminate\Validation\ValidationException;
use Knuckles\Scribe\Attributes\Endpoint;
use Knuckles\Scribe\Attributes\Group;
use PDOException;
use RuntimeException;

/**
 * F0010 (Swap) - docs/prd design spec Section 7 langkah 7 & Section 12.
 */
#[Group('Penyusunan Itinerary', 'Langkah menyusun itinerary: minat dan bobot, hotel atau titik awal, generate, lalu tukar atau tandai stop.')]
class ItineraryItemController extends Controller
{
    #[Endpoint('Kandidat pengganti stop', 'Langkah 4. Tempat sejenis yang belum dipakai di trip, diurutkan skor TOPSIS.')]
    public function swapCandidates(Request $request, ItineraryItem $itineraryItem, SwapCandidateFinder $finder)
    {
        $trip = $this->tripOf($itineraryItem);

        if (! $trip->isReadableBy($request->user())) {
            abort(403);
        }

        $limit = min(max((int) $request->integer('limit', 10), 1), 50);

        $candidates = $finder->rankedCandidates($itineraryItem)->take($limit);

        return response()->json([
            'data' => $candidates->map(fn ($candidate) => [
                'places_id' => $candidate['place']->places_id,
                'name' => $candidate['place']->name,
                'type' => $candidate['place']->type,
                'kecamatan' => $candidate['place']->kecamatan,
                'photo_url' => $candidate['place']->photo_url,
                'estimated_cost_idr' => $candidate['place']->estimated_cost_idr,
                'estimated_visit_minutes' => $candidate['place']->estimated_visit_minutes,
                'lat' => (float) $candidate['place']->lat,
                'lng' => (float) $candidate['place']->lng,
                'rating' => $candidate['place']->ratingBlend(),
                // The weather swap (F025) puts indoor places first.
                'is_outdoor' => (bool) $candidate['place']->is_outdoor,
                'topsis_score' => $candidate['topsis_score'],
            ])->values(),
        ]);
    }

    #[Endpoint('Tukar stop', 'Langkah 4. Mengganti tempat satu stop lalu menyusun ulang rute harinya.')]
    public function update(Request $request, ItineraryItem $itineraryItem, SwapCandidateFinder $finder, ItineraryGenerator $generator)
    {
        $day = $itineraryItem->day;
        $trip = $this->tripOf($itineraryItem);

        if (! $trip->isOwnedBy($request->user())) {
            abort(403);
        }

        $data = $request->validate([
            'places_id' => ['required', 'integer', Rule::exists('places', 'places_id')->whereNull('deleted_at')],
        ]);

        $newPlace = Place::findOrFail($data['places_id']);

        // Any place may be picked by hand (topsis_score null), but not one closed that day: the day's clock could not be planned.
        $weekday = Carbon::parse($trip->start_date)->addDays($day->day_number - 1)->dayOfWeekIso;
        if (OpeningHours::isOpenOn($newPlace->opening_hours, $weekday) === false) {
            return response()->json([
                'message' => __('Tempat ini tutup pada hari itu.'),
                'errors' => ['places_id' => [__('Tempat ini tutup pada hari itu.')]],
            ], 422);
        }

        $topsisScore = $finder->scoreFor($itineraryItem, $newPlace);

        try {
            DB::transaction(function () use ($itineraryItem, $data, $topsisScore, $generator, $trip, $day) {
                // Two swaps at once could both pick this place; the second waits here and then sees the first.
                Trip::whereKey($trip->trips_id)->lockForUpdate()->first();
                $usedElsewhere = ItineraryItem::query()
                    ->whereHas('day', fn ($dayQuery) => $dayQuery->where('trips_id', $trip->trips_id))
                    ->where('itinerary_items_id', '!=', $itineraryItem->itinerary_items_id)
                    ->where('places_id', $data['places_id'])
                    ->exists();
                if ($usedElsewhere) {
                    throw ValidationException::withMessages(['places_id' => [__('Tempat ini sudah dipakai di hari lain pada trip yang sama.')]]);
                }

                $itineraryItem->update([
                    'places_id' => $data['places_id'],
                    'topsis_score' => $topsisScore,
                    // The replacement comes from the recommendations, so it is
                    // no longer the user's own must-visit pick.
                    'source' => 'recommended',
                    'visited_at' => null,
                    'custom_name' => null,
                    'custom_lat' => null,
                    'custom_lng' => null,
                    'custom_visit_minutes' => null,
                ]);

                // The review was about the old place, not this stop any more.
                PlaceReview::where('itinerary_items_id', $itineraryItem->itinerary_items_id)->update(['itinerary_items_id' => null]);

                $generator->resequenceDay($trip, $day);
            });
        } catch (PDOException $exception) {
            // Also a RuntimeException, but its message is SQL: logged as a 500, not shown.
            throw $exception;
        } catch (RuntimeException $exception) {
            throw ValidationException::withMessages(['places_id' => [__($exception->getMessage())]]);
        }

        $day->load(['items' => fn ($itemQuery) => $itemQuery->orderBy('visit_order')]);

        return response()->json([
            'itinerary_days_id' => $day->itinerary_days_id,
            'items' => $day->items->map(fn ($item) => [
                'itinerary_items_id' => $item->itinerary_items_id,
                'places_id' => $item->places_id,
                'visit_order' => $item->visit_order,
                'topsis_score' => $item->topsis_score,
                'source' => $item->source,
                'polyline_to_here' => $item->polyline_to_here,
                'visited_at' => $item->visited_at,
            ])->values(),
        ]);
    }

    /**
     * F013 (docs/prd design spec Section 8 & 12) - tandai kunjungan sebuah
     * stop. Dipanggil otomatis dari mobile saat geofence entry terpicu, atau
     * manual (tombol/long-press di peta) kalau geofence tidak kepicu.
     * Body {"visited": true|false} sets the state (safe to repeat); without
     * it the call toggles, for app builds from before 2026-12-07. Tidak ada
     * verifikasi lokasi device di sisi server (bukan sistem anti-fraud,
     * cuma buat visualisasi progres - lihat Section 8).
     */
    #[Endpoint('Tandai dikunjungi', 'Langkah 5. visited: true menandai, false membatalkan; aman diulang. Tanpa visited, memanggil lagi membatalkan tanda kunjungan.')]
    public function visit(Request $request, ItineraryItem $itineraryItem)
    {
        $trip = $this->tripOf($itineraryItem);

        if (! $trip->isOwnedBy($request->user())) {
            abort(403);
        }

        $data = $request->validate(['visited' => ['sometimes', 'boolean']]);

        // With "visited" the call sets the state, so a retry or a second device
        // cannot undo it; without it (older app builds) it still toggles.
        $isVisited = array_key_exists('visited', $data) ? $request->boolean('visited') : $itineraryItem->visited_at === null;

        if ($isVisited !== ($itineraryItem->visited_at !== null)) {
            $itineraryItem->update(['visited_at' => $isVisited ? Carbon::now() : null]);
        }

        return response()->json([
            'itinerary_items_id' => $itineraryItem->itinerary_items_id,
            'visited_at' => $itineraryItem->visited_at,
        ]);
    }

    /**
     * A deleted trip keeps its stops (soft delete), but ->trip skips it and
     * returns null; a screen still open on it gets a 404, not a crash.
     */
    private function tripOf(ItineraryItem $itineraryItem): Trip
    {
        return $itineraryItem->day->trip ?? abort(404);
    }
}
