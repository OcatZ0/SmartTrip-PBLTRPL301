<?php

namespace Tests\Feature;

use App\Models\Category;
use App\Models\ItineraryItem;
use App\Models\Place;
use App\Models\PlaceReview;
use App\Models\Trip;
use App\Models\User;
use App\Services\Itinerary\HotelRecommender;
use App\Services\Itinerary\ItineraryGenerator;
use App\Services\Places\OpeningHours;
use Carbon\Carbon;
use Exception;
use Illuminate\Database\QueryException;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Http;
use Tests\TestCase;

class ItineraryGenerationTest extends TestCase
{
    use RefreshDatabase;

    private function authHeader(User $user): array
    {
        return ['Authorization' => 'Bearer '.$user->createToken('test')->plainTextToken];
    }

    private function makeTrip(User $owner, array $overrides = []): Trip
    {
        return Trip::create(array_merge([
            'users_id' => $owner->users_id, 'title' => 'Trip', 'num_days' => 2,
            'budget_total' => 1000000, 'start_date' => now()->addWeek()->toDateString(),
        ], $overrides));
    }

    private function makePlace(array $overrides = []): Place
    {
        return Place::create(array_merge([
            'name' => 'Tempat', 'type' => 'attraction', 'lat' => 1.15, 'lng' => 104.05,
            'address' => 'Batam', 'source' => 'google', 'external_place_id' => uniqid('gp-'),
            'estimated_visit_minutes' => 60,
        ], $overrides));
    }

    /**
     * OpenRouteService dipalsukan: respons menyesuaikan jumlah waypoint
     * yang dikirim, 10 menit tiap leg.
     */
    private function fakeRoutes(): void
    {
        Http::fake([
            'api.heigit.org/openrouteservice/*' => fn ($request) => Http::response(self::orsRoute(count($request['coordinates']))),
        ]);
    }

    /**
     * OpenRouteService GeoJSON response for any number of waypoints: every
     * leg takes 10 minutes and is a straight two-point line.
     */
    private static function orsRoute(int $waypointCount): array
    {
        $coordinates = [];
        for ($waypoint = 0; $waypoint < $waypointCount; $waypoint++) {
            $coordinates[] = [104.0 + $waypoint / 100, 1.1 + $waypoint / 100];
        }

        return ['features' => [[
            'geometry' => ['type' => 'LineString', 'coordinates' => $coordinates],
            'properties' => [
                'segments' => array_fill(0, max($waypointCount - 1, 0), ['duration' => 600.0, 'distance' => 5000.0]),
                'way_points' => range(0, $waypointCount - 1),
            ],
        ]]];
    }

    // --- weights ---

    public function test_weights_normalizes_ratings_and_stores_interest_categories(): void
    {
        $user = User::factory()->create();
        $trip = $this->makeTrip($user);
        $beach = Category::create(['name_id' => 'Pantai', 'name_en' => 'Beach', 'slug' => 'pantai']);
        $culinary = Category::create(['name_id' => 'Kuliner', 'name_en' => 'Culinary', 'slug' => 'kuliner']);

        $response = $this->withHeaders($this->authHeader($user))->postJson("/api/trips/{$trip->trips_id}/weights", [
            'category_ids' => [$beach->categories_id, $culinary->categories_id],
            'rating_kategori' => 8, 'rating_jarak' => 4, 'rating_anggaran' => 4, 'rating_rating' => 4,
        ]);

        $response->assertOk();
        $trip->refresh();
        $this->assertEqualsWithDelta(0.4, (float) $trip->weight_kategori, 0.001);
        $this->assertEqualsWithDelta(0.2, (float) $trip->weight_jarak, 0.001);
        $this->assertCount(2, $trip->interestCategories);
    }

    public function test_a_stranger_cannot_change_the_weights(): void
    {
        $owner = User::factory()->create();
        $trip = $this->makeTrip($owner, ['weight_kategori' => 0.25]);
        $category = Category::create(['name_id' => 'Pantai', 'name_en' => 'Beach', 'slug' => 'pantai']);

        $this->withHeaders($this->authHeader(User::factory()->create()))->postJson("/api/trips/{$trip->trips_id}/weights", [
            'category_ids' => [$category->categories_id],
            'rating_kategori' => 10, 'rating_jarak' => 0, 'rating_anggaran' => 0, 'rating_rating' => 0,
        ])->assertForbidden();

        $this->assertEqualsWithDelta(0.25, (float) $trip->fresh()->weight_kategori, 0.001);
        $this->assertCount(0, $trip->interestCategories);
    }

    // --- hotel ---

    public function test_hotel_can_be_set_from_the_catalog(): void
    {
        $user = User::factory()->create();
        $trip = $this->makeTrip($user);
        $hotel = $this->makePlace(['type' => 'lodging', 'name' => 'Hotel Batam']);

        $response = $this->withHeaders($this->authHeader($user))
            ->postJson("/api/trips/{$trip->trips_id}/hotel", ['places_id' => $hotel->places_id]);

        $response->assertOk();
        // Simple mode: every day starts at the hotel.
        $this->assertSame([$hotel->places_id], $trip->days()->pluck('start_places_id')->unique()->values()->all());
        $this->assertSame($trip->num_days, $trip->days()->count());
    }

    public function test_a_viewer_cannot_change_the_hotel(): void
    {
        $owner = User::factory()->create();
        $viewer = User::factory()->create();
        $trip = $this->readyTrip($owner);
        $trip->viewers()->attach($viewer->users_id, ['added_at' => now()]);
        $before = $trip->days()->pluck('start_places_id')->all();
        $other = $this->makePlace(['type' => 'lodging', 'name' => 'Hotel Lain']);

        $this->withHeaders($this->authHeader($viewer))
            ->postJson("/api/trips/{$trip->trips_id}/hotel", ['places_id' => $other->places_id])
            ->assertForbidden();

        $this->assertSame($before, $trip->days()->pluck('start_places_id')->all());
    }

    public function test_a_stranger_cannot_read_the_hotel_options(): void
    {
        $trip = $this->makeTrip(User::factory()->create());

        $this->withHeaders($this->authHeader(User::factory()->create()))
            ->getJson("/api/trips/{$trip->trips_id}/hotel-options")
            ->assertForbidden();
    }

    public function test_hotel_can_be_set_as_a_custom_pin(): void
    {
        $user = User::factory()->create();
        $trip = $this->makeTrip($user);

        $response = $this->withHeaders($this->authHeader($user))
            ->postJson("/api/trips/{$trip->trips_id}/hotel", [
                'custom_name' => 'Rumah Saudara', 'custom_lat' => 1.13, 'custom_lng' => 104.03,
            ]);

        $response->assertOk();
        $day = $trip->days()->orderBy('day_number')->first();
        $this->assertNull($day->start_places_id);
        $this->assertSame('Rumah Saudara', $day->start_custom_name);
        $this->assertSame('Rumah Saudara', $response->json('days.0.start.name'));
    }

    public function test_hotel_options_ranks_lodgings_by_topsis(): void
    {
        $user = User::factory()->create();
        $trip = $this->makeTrip($user);
        $trip->update(['weight_kategori' => 0.25, 'weight_jarak' => 0.25, 'weight_anggaran' => 0.25, 'weight_rating' => 0.25]);

        // Near + cheap should clearly outrank far + expensive.
        $this->makePlace([
            'type' => 'lodging', 'name' => 'Hotel Dekat', 'lat' => 1.150, 'lng' => 104.050,
            'estimated_cost_idr' => 100000,
        ]);
        $this->makePlace([
            'type' => 'lodging', 'name' => 'Hotel Jauh', 'lat' => 1.500, 'lng' => 104.500,
            'estimated_cost_idr' => 900000, 'external_place_id' => 'gp-far',
        ]);
        $this->makePlace([
            'type' => 'attraction', 'name' => 'Wishlist Anchor', 'lat' => 1.151, 'lng' => 104.051,
            'external_place_id' => 'gp-anchor',
        ]);
        $anchor = Place::where('name', 'Wishlist Anchor')->first();
        $trip->wishlistPlaces()->create(['places_id' => $anchor->places_id]);

        $response = $this->withHeaders($this->authHeader($user))
            ->getJson("/api/trips/{$trip->trips_id}/hotel-options");

        $response->assertOk();
        $this->assertSame('Hotel Dekat', $response->json('data.0.name'));
    }

    public function test_hotel_options_without_a_wishlist_center_on_the_best_rated_places(): void
    {
        $user = User::factory()->create();
        $trip = $this->makeTrip($user);
        $near = $this->makePlace(['type' => 'attraction', 'name' => 'Disukai', 'lat' => 1.150, 'lng' => 104.050, 'external_place_id' => 'gp-liked']);
        PlaceReview::create(['places_id' => $near->places_id, 'users_id' => $user->users_id, 'rating' => 5]);
        $this->makePlace(['type' => 'lodging', 'name' => 'Hotel Dekat', 'lat' => 1.151, 'lng' => 104.051, 'external_place_id' => 'gp-h1']);

        $response = $this->withHeaders($this->authHeader($user))
            ->getJson("/api/trips/{$trip->trips_id}/hotel-options");

        $response->assertOk();
        $this->assertSame('Hotel Dekat', $response->json('data.0.name'));
    }

    public function test_hotel_options_is_empty_when_trip_has_own_hotel(): void
    {
        $user = User::factory()->create();
        $trip = $this->makeTrip($user, ['has_own_hotel' => true]);
        $this->makePlace(['type' => 'lodging']);

        $response = $this->withHeaders($this->authHeader($user))
            ->getJson("/api/trips/{$trip->trips_id}/hotel-options");

        $response->assertOk();
        $this->assertCount(0, $response->json('data'));
    }

    // --- generate: preconditions ---

    public function test_generate_requires_weights_to_be_set_first(): void
    {
        $user = User::factory()->create();
        $trip = $this->makeTrip($user);
        $hotel = $this->makePlace(['type' => 'lodging']);
        $this->setTripStart($trip, ['start_places_id' => $hotel->places_id]);

        $response = $this->withHeaders($this->authHeader($user))
            ->postJson("/api/trips/{$trip->trips_id}/generate");

        $response->assertUnprocessable();
    }

    public function test_generate_requires_a_hotel_to_be_set_first(): void
    {
        $user = User::factory()->create();
        $trip = $this->makeTrip($user);
        $category = Category::create(['name_id' => 'Pantai', 'name_en' => 'Beach', 'slug' => 'pantai']);
        $trip->interestCategories()->attach($category->categories_id);
        $trip->update(['weight_kategori' => 0.25, 'weight_jarak' => 0.25, 'weight_anggaran' => 0.25, 'weight_rating' => 0.25]);

        $response = $this->withHeaders($this->authHeader($user))
            ->postJson("/api/trips/{$trip->trips_id}/generate");

        $response->assertUnprocessable();
    }

    public function test_a_non_owner_cannot_generate(): void
    {
        $owner = User::factory()->create();
        $stranger = User::factory()->create();
        $trip = $this->makeTrip($owner);

        $response = $this->withHeaders($this->authHeader($stranger))
            ->postJson("/api/trips/{$trip->trips_id}/generate");

        $response->assertForbidden();
    }

    // --- generate: full pipeline ---

    private function readyTrip(User $user, int $numDays = 2): Trip
    {
        $trip = $this->makeTrip($user, ['num_days' => $numDays]);
        $category = Category::create(['name_id' => 'Pantai', 'name_en' => 'Beach', 'slug' => 'pantai']);
        $hotel = $this->makePlace([
            'type' => 'lodging', 'name' => 'Hotel Batam', 'lat' => 1.1300, 'lng' => 104.0300,
            'external_place_id' => 'gp-hotel',
        ]);
        $trip->interestCategories()->attach($category->categories_id);
        $trip->update([
            'weight_kategori' => 0.25, 'weight_jarak' => 0.25, 'weight_anggaran' => 0.25, 'weight_rating' => 0.25,
        ]);
        $this->setTripStart($trip, ['start_places_id' => $hotel->places_id]);

        return $trip->fresh();
    }

    public function test_generate_builds_an_itinerary_from_wishlist_and_fills_empty_slots_with_recommendations(): void
    {
        $user = User::factory()->create();
        $trip = $this->readyTrip($user, 2);
        $category = $trip->interestCategories()->first();

        $wishlistA = $this->makePlace(['name' => 'Wishlist A', 'lat' => 1.1301, 'lng' => 104.0301, 'external_place_id' => 'gp-wa']);
        $wishlistB = $this->makePlace(['name' => 'Wishlist B', 'lat' => 1.4800, 'lng' => 104.4800, 'external_place_id' => 'gp-wb']);
        $trip->wishlistPlaces()->create(['places_id' => $wishlistA->places_id]);
        $trip->wishlistPlaces()->create(['places_id' => $wishlistB->places_id]);

        $recommended = $this->makePlace(['name' => 'Rekomendasi', 'lat' => 1.1305, 'lng' => 104.0305, 'external_place_id' => 'gp-rec']);
        $recommended->categories()->attach($category->categories_id);

        $this->fakeRoutes();

        $response = $this->withHeaders($this->authHeader($user))
            ->postJson("/api/trips/{$trip->trips_id}/generate");

        $response->assertOk();
        $days = $response->json('days');
        $this->assertCount(2, $days);

        $allPlaceIds = collect($days)->flatMap(fn ($day) => collect($day['items'])->pluck('places_id'));
        $this->assertContains($wishlistA->places_id, $allPlaceIds);
        $this->assertContains($wishlistB->places_id, $allPlaceIds);

        // No place appears on more than one day (US4 acceptance criteria).
        $this->assertSame($allPlaceIds->count(), $allPlaceIds->unique()->count());

        $this->assertDatabaseHas('itinerary_days', ['trips_id' => $trip->trips_id]);
        $this->assertDatabaseCount('itinerary_items', $allPlaceIds->count());
    }

    public function test_a_custom_pin_wishlist_item_becomes_a_stop_with_its_pin_snapshot(): void
    {
        $user = User::factory()->create();
        $trip = $this->readyTrip($user, 1);
        $trip->wishlistPlaces()->create([
            'custom_name' => 'Rumah Saudara', 'custom_lat' => 1.1302, 'custom_lng' => 104.0302,
            'custom_visit_minutes' => 45,
        ]);

        $this->fakeRoutes();

        $response = $this->withHeaders($this->authHeader($user))
            ->postJson("/api/trips/{$trip->trips_id}/generate");

        $response->assertOk();
        $this->assertDatabaseHas('itinerary_items', [
            'places_id' => null,
            'source' => 'wishlist',
            'custom_name' => 'Rumah Saudara',
            'custom_visit_minutes' => 45,
        ]);

        $detail = $this->withHeaders($this->authHeader($user))->getJson("/api/trips/{$trip->trips_id}");
        $stop = collect($detail->json('days.0.items'))->firstWhere('custom_name', 'Rumah Saudara');
        $this->assertNull($stop['place']);
        $this->assertEqualsWithDelta(1.1302, (float) $stop['custom_lat'], 0.0001);
    }

    public function test_wishlist_items_are_geographically_clustered_into_separate_days(): void
    {
        $user = User::factory()->create();
        $trip = $this->readyTrip($user, 2);

        // Two tight clusters far apart from each other.
        $clusterA1 = $this->makePlace(['name' => 'A1', 'lat' => 1.1300, 'lng' => 104.0300, 'external_place_id' => 'gp-a1']);
        $clusterA2 = $this->makePlace(['name' => 'A2', 'lat' => 1.1310, 'lng' => 104.0310, 'external_place_id' => 'gp-a2']);
        $clusterB1 = $this->makePlace(['name' => 'B1', 'lat' => 1.5000, 'lng' => 104.5000, 'external_place_id' => 'gp-b1']);
        $clusterB2 = $this->makePlace(['name' => 'B2', 'lat' => 1.5010, 'lng' => 104.5010, 'external_place_id' => 'gp-b2']);

        foreach ([$clusterA1, $clusterA2, $clusterB1, $clusterB2] as $place) {
            $trip->wishlistPlaces()->create(['places_id' => $place->places_id]);
        }

        $this->fakeRoutes();

        $response = $this->withHeaders($this->authHeader($user))
            ->postJson("/api/trips/{$trip->trips_id}/generate");

        $response->assertOk();
        $days = collect($response->json('days'));

        $dayOfA1 = $days->first(fn ($day) => collect($day['items'])->contains('places_id', $clusterA1->places_id));
        $dayOfA2 = $days->first(fn ($day) => collect($day['items'])->contains('places_id', $clusterA2->places_id));
        $dayOfB1 = $days->first(fn ($day) => collect($day['items'])->contains('places_id', $clusterB1->places_id));

        $this->assertSame($dayOfA1['day_number'], $dayOfA2['day_number']);
        $this->assertNotSame($dayOfA1['day_number'], $dayOfB1['day_number']);
    }

    public function test_a_wishlist_stop_has_no_topsis_score(): void
    {
        $user = User::factory()->create();
        $trip = $this->readyTrip($user, 1);
        $wishlist = $this->makePlace(['name' => 'Wishlist', 'lat' => 1.1301, 'lng' => 104.0301, 'external_place_id' => 'gp-w']);
        $trip->wishlistPlaces()->create(['places_id' => $wishlist->places_id]);

        $this->fakeRoutes();

        $response = $this->withHeaders($this->authHeader($user))
            ->postJson("/api/trips/{$trip->trips_id}/generate");

        $response->assertOk();
        $items = collect($response->json('days.0.items'));
        $wishlistItem = $items->firstWhere('places_id', $wishlist->places_id);

        $this->assertSame('wishlist', $wishlistItem['source']);
        $this->assertNull($wishlistItem['topsis_score']);
    }

    public function test_regenerating_replaces_the_previous_itinerary(): void
    {
        $user = User::factory()->create();
        $trip = $this->readyTrip($user, 1);
        $wishlist = $this->makePlace(['name' => 'Wishlist', 'lat' => 1.1301, 'lng' => 104.0301, 'external_place_id' => 'gp-w']);
        $trip->wishlistPlaces()->create(['places_id' => $wishlist->places_id]);
        $this->fakeRoutes();

        $headers = $this->authHeader($user);
        $this->withHeaders($headers)->postJson("/api/trips/{$trip->trips_id}/generate")->assertOk();
        $firstStops = ItineraryItem::count();

        $this->withHeaders($headers)->postJson("/api/trips/{$trip->trips_id}/generate")->assertOk();

        $this->assertGreaterThan(0, $firstStops);
        $this->assertSame($firstStops, ItineraryItem::count());
        $this->assertSame(1, ItineraryItem::where('places_id', $wishlist->places_id)->count());
    }

    public function test_a_wishlist_place_deleted_from_the_catalog_is_left_out(): void
    {
        $user = User::factory()->create();
        $trip = $this->readyTrip($user, 1);
        $closed = $this->makePlace(['name' => 'Tutup', 'lat' => 1.1301, 'lng' => 104.0301, 'external_place_id' => 'gp-closed']);
        $trip->wishlistPlaces()->create(['places_id' => $closed->places_id]);
        $closed->delete();
        $this->fakeRoutes();

        $this->withHeaders($this->authHeader($user))->postJson("/api/trips/{$trip->trips_id}/generate")->assertOk();

        $this->assertSame(0, ItineraryItem::where('places_id', $closed->places_id)->count());
    }

    public function test_a_day_with_no_reachable_stops_is_flagged_tidak_muat(): void
    {
        $user = User::factory()->create();
        // No places in the catalog at all besides the hotel - nothing to
        // recommend, day should come back empty and flagged.
        $trip = $this->readyTrip($user, 1);

        $this->fakeRoutes();

        $response = $this->withHeaders($this->authHeader($user))
            ->postJson("/api/trips/{$trip->trips_id}/generate");

        $response->assertOk();
        $this->assertTrue($response->json('days.0.tidak_muat'));
        $this->assertCount(0, $response->json('days.0.items'));
    }

    public function test_generate_shows_up_in_the_trip_detail_afterward(): void
    {
        $user = User::factory()->create();
        $trip = $this->readyTrip($user, 1);
        $wishlist = $this->makePlace(['name' => 'Wishlist', 'lat' => 1.1301, 'lng' => 104.0301, 'external_place_id' => 'gp-w', 'estimated_cost_idr' => 25000]);
        $trip->wishlistPlaces()->create(['places_id' => $wishlist->places_id]);
        $this->fakeRoutes();

        $headers = $this->authHeader($user);
        $this->withHeaders($headers)->postJson("/api/trips/{$trip->trips_id}/generate")->assertOk();

        $response = $this->withHeaders($headers)->getJson("/api/trips/{$trip->trips_id}");

        $response->assertOk();
        $this->assertCount(1, $response->json('days'));
        $this->assertNotEmpty($response->json('days.0.items'));
        $this->assertNotNull($response->json('days.0.items.0.polyline_to_here'));
        // The PDF adds these up against the budget.
        $stop = collect($response->json('days.0.items'))->firstWhere('places_id', $wishlist->places_id);
        $this->assertSame(25000, $stop['place']['estimated_cost_idr']);
    }

    // --- opening hours (tingkat 1) ---

    /**
     * Stored hours closed on the given ISO weekdays and open 09:00-17:00 on the others.
     */
    private static function hoursClosedOn(array $isoWeekdays): array
    {
        $rows = [];
        foreach (array_keys(OpeningHours::DAYS) as $index => $day) {
            $rows[$day] = in_array($index + 1, $isoWeekdays, true)
                ? ['state' => 'closed']
                : ['state' => 'open', 'open' => '09:00', 'close' => '17:00'];
        }

        return OpeningHours::fromForm($rows);
    }

    private function nextSaturday(): string
    {
        return now()->next(Carbon::SATURDAY)->toDateString();
    }

    public function test_a_place_closed_on_the_trip_day_is_not_recommended(): void
    {
        $user = User::factory()->create();
        $trip = $this->readyTrip($user, 1);
        $trip->update(['start_date' => $this->nextSaturday()]);
        $category = $trip->interestCategories()->first();

        $closed = $this->makePlace(['name' => 'Tutup Sabtu', 'lat' => 1.1301, 'lng' => 104.0301, 'opening_hours' => self::hoursClosedOn([6])]);
        $open = $this->makePlace(['name' => 'Buka Sabtu', 'lat' => 1.1302, 'lng' => 104.0302, 'opening_hours' => self::hoursClosedOn([1])]);
        $unknown = $this->makePlace(['name' => 'Jam Tidak Diketahui', 'lat' => 1.1303, 'lng' => 104.0303]);
        foreach ([$closed, $open, $unknown] as $place) {
            $place->categories()->attach($category->categories_id);
        }
        $this->fakeRoutes();

        $response = $this->withHeaders($this->authHeader($user))->postJson("/api/trips/{$trip->trips_id}/generate");

        $response->assertOk();
        $placeIds = collect($response->json('days.0.items'))->pluck('places_id');
        $this->assertNotContains($closed->places_id, $placeIds);
        $this->assertContains($open->places_id, $placeIds);
        // Unknown hours count as open.
        $this->assertContains($unknown->places_id, $placeIds);
    }

    public function test_a_place_is_used_only_when_the_day_reaches_it_inside_its_hours_and_lunch_is_kept(): void
    {
        $user = User::factory()->create();
        $trip = $this->readyTrip($user, 1);
        $category = $trip->interestCategories()->first();
        $everyDay = fn (string $open, string $close) => array_fill_keys(array_keys(OpeningHours::DAYS), [[$open, $close]]);

        $evening = $this->makePlace(['name' => 'Kafe Malam', 'type' => 'culinary', 'lat' => 1.1301, 'lng' => 104.0301, 'opening_hours' => $everyDay('20:00', '24:00')]);
        $lunch = $this->makePlace(['name' => 'Warung Siang', 'type' => 'culinary', 'lat' => 1.1302, 'lng' => 104.0302, 'opening_hours' => $everyDay('11:00', '15:00')]);
        $afternoon = $this->makePlace(['name' => 'Buka Sore', 'lat' => 1.1303, 'lng' => 104.0303, 'opening_hours' => $everyDay('15:00', '22:00')]);
        $morning = $this->makePlace(['name' => 'Pantai Pagi', 'lat' => 1.1304, 'lng' => 104.0304, 'estimated_visit_minutes' => 120]);
        foreach ([$evening, $lunch, $afternoon, $morning] as $place) {
            $place->categories()->attach($category->categories_id);
        }
        $this->fakeRoutes();

        $response = $this->withHeaders($this->authHeader($user))->postJson("/api/trips/{$trip->trips_id}/generate");

        $response->assertOk();
        // The day runs 09:00-19:00: the evening cafe would only open after it ends.
        $order = collect($response->json('days.0.items'))->sortBy('visit_order')->pluck('places_id')->values()->all();
        $this->assertSame([$morning->places_id, $lunch->places_id, $afternoon->places_id], $order);
    }

    public function test_a_wishlist_place_moves_off_its_closed_day(): void
    {
        $user = User::factory()->create();
        $trip = $this->readyTrip($user, 2);
        $trip->update(['start_date' => $this->nextSaturday()]);
        $museum = $this->makePlace(['name' => 'Museum Tutup Sabtu', 'lat' => 1.1301, 'lng' => 104.0301, 'opening_hours' => self::hoursClosedOn([6])]);
        $trip->wishlistPlaces()->create(['places_id' => $museum->places_id]);
        $this->fakeRoutes();

        $response = $this->withHeaders($this->authHeader($user))->postJson("/api/trips/{$trip->trips_id}/generate");

        $response->assertOk()->assertJsonPath('closed_wishlist_places', []);
        $dayOfMuseum = collect($response->json('days'))
            ->first(fn ($day) => collect($day['items'])->contains('places_id', $museum->places_id));
        // Day 1 is Saturday, day 2 Sunday.
        $this->assertSame(2, $dayOfMuseum['day_number']);
    }

    public function test_a_wishlist_place_closed_on_every_trip_day_is_left_out_and_reported(): void
    {
        $user = User::factory()->create();
        $trip = $this->readyTrip($user, 2);
        $trip->update(['start_date' => $this->nextSaturday()]);
        $office = $this->makePlace(['name' => 'Tutup Akhir Pekan', 'lat' => 1.1301, 'lng' => 104.0301, 'opening_hours' => self::hoursClosedOn([6, 7])]);
        $trip->wishlistPlaces()->create(['places_id' => $office->places_id]);
        $this->fakeRoutes();

        $response = $this->withHeaders($this->authHeader($user))->postJson("/api/trips/{$trip->trips_id}/generate");

        $response->assertOk()
            ->assertJsonPath('closed_wishlist_places', ['Tutup Akhir Pekan'])
            ->assertJsonPath('dropped_wishlist_places', []);
        $allPlaceIds = collect($response->json('days'))->flatMap(fn ($day) => collect($day['items'])->pluck('places_id'));
        $this->assertNotContains($office->places_id, $allPlaceIds);
    }

    // --- start and end per day ---

    public function test_a_new_trip_gets_one_day_row_per_day(): void
    {
        $user = User::factory()->create();

        $response = $this->withHeaders($this->authHeader($user))->postJson('/api/trips', [
            'num_days' => 3, 'budget_total' => 1000000, 'start_date' => now()->addWeek()->toDateString(),
        ]);

        $response->assertCreated();
        $trip = Trip::find($response->json('trips_id'));
        $this->assertSame([1, 2, 3], $trip->days()->orderBy('day_number')->pluck('day_number')->all());
    }

    public function test_a_day_starting_at_another_hotel_gets_the_wishlist_near_that_hotel(): void
    {
        $user = User::factory()->create();
        $trip = $this->readyTrip($user, 2);
        $farHotel = $this->makePlace(['type' => 'lodging', 'name' => 'Hotel Jauh', 'lat' => 1.5000, 'lng' => 104.5000]);
        $trip->days()->where('day_number', 2)->update(['start_places_id' => $farHotel->places_id]);

        $near = $this->makePlace(['name' => 'Dekat Hotel 1', 'lat' => 1.1310, 'lng' => 104.0310]);
        $far = $this->makePlace(['name' => 'Dekat Hotel 2', 'lat' => 1.5010, 'lng' => 104.5010]);
        foreach ([$far, $near] as $place) {
            $trip->wishlistPlaces()->create(['places_id' => $place->places_id]);
        }
        $this->fakeRoutes();

        $response = $this->withHeaders($this->authHeader($user))->postJson("/api/trips/{$trip->trips_id}/generate");

        $response->assertOk();
        $dayOf = fn (Place $place) => collect($response->json('days'))
            ->first(fn ($day) => collect($day['items'])->contains('places_id', $place->places_id))['day_number'] ?? null;
        $this->assertSame(1, $dayOf($near));
        $this->assertSame(2, $dayOf($far));
    }

    public function test_a_day_ending_elsewhere_visits_the_stop_nearest_that_end_last(): void
    {
        $user = User::factory()->create();
        $trip = $this->readyTrip($user, 1);
        // The hotel is at 1.13, 104.03; the day ends a little east of it.
        $trip->days()->update(['end_custom_name' => 'Hotel Kedua', 'end_lat' => 1.1300, 'end_lng' => 104.0500]);

        $nearEnd = $this->makePlace(['name' => 'Dekat Akhir', 'lat' => 1.1300, 'lng' => 104.0500]);
        $north = $this->makePlace(['name' => 'Utara', 'lat' => 1.2000, 'lng' => 104.0300]);
        foreach ([$nearEnd, $north] as $place) {
            $trip->wishlistPlaces()->create(['places_id' => $place->places_id]);
        }
        $this->fakeRoutes();

        $response = $this->withHeaders($this->authHeader($user))->postJson("/api/trips/{$trip->trips_id}/generate");

        $response->assertOk();
        // Nearest-first alone would go to "Dekat Akhir" first.
        $wishlistOrder = collect($response->json('days.0.items'))
            ->whereIn('places_id', [$nearEnd->places_id, $north->places_id])
            ->sortBy('visit_order')
            ->pluck('places_id')
            ->values()
            ->all();
        $this->assertSame([$north->places_id, $nearEnd->places_id], $wishlistOrder);
        $this->assertNotNull($trip->days()->first()->polyline_to_end);
    }

    public function test_changing_a_days_points_after_generating_recomputes_only_that_days_route(): void
    {
        $user = User::factory()->create();
        $trip = $this->readyTrip($user, 2);
        $wishlist = $this->makePlace(['name' => 'Wishlist', 'lat' => 1.1310, 'lng' => 104.0310]);
        $trip->wishlistPlaces()->create(['places_id' => $wishlist->places_id]);
        $this->fakeRoutes();
        $headers = $this->authHeader($user);
        $this->withHeaders($headers)->postJson("/api/trips/{$trip->trips_id}/generate")->assertOk();
        $placesBefore = $trip->days()->with('items')->get()->mapWithKeys(fn ($day) => [$day->day_number => $day->items->pluck('places_id')->sort()->values()->all()]);
        $callsBefore = count(Http::recorded());

        $response = $this->withHeaders($headers)->putJson("/api/trips/{$trip->trips_id}/days/1/points", [
            'end' => ['custom_name' => 'Rumah Teman', 'custom_lat' => 1.1400, 'custom_lng' => 104.0400],
        ]);

        $response->assertOk()
            ->assertJsonPath('days.0.end.name', 'Rumah Teman')
            ->assertJsonPath('days.0.has_own_end', true)
            ->assertJsonPath('days.1.has_own_end', false);
        $this->assertSame(1, count(Http::recorded()) - $callsBefore);
        $placesAfter = $trip->days()->with('items')->get()->mapWithKeys(fn ($day) => [$day->day_number => $day->items->pluck('places_id')->sort()->values()->all()]);
        $this->assertSame($placesBefore->all(), $placesAfter->all());

        $reset = $this->withHeaders($headers)->putJson("/api/trips/{$trip->trips_id}/days/1/points", ['end' => null]);
        $reset->assertOk()->assertJsonPath('days.0.has_own_end', false)->assertJsonPath('days.0.end.name', 'Hotel Batam');
    }

    public function test_a_day_whose_new_route_fails_loses_its_old_roads(): void
    {
        $user = User::factory()->create();
        $trip = $this->readyTrip($user, 1);
        $wishlist = $this->makePlace(['name' => 'Wishlist', 'lat' => 1.1310, 'lng' => 104.0310]);
        $trip->wishlistPlaces()->create(['places_id' => $wishlist->places_id]);
        $isBusy = false;
        Http::fake(['api.heigit.org/openrouteservice/*' => function ($request) use (&$isBusy) {
            return $isBusy
                ? Http::response([], 429)
                : Http::response(self::orsRoute(count($request['coordinates'])));
        }]);
        $headers = $this->authHeader($user);
        $this->withHeaders($headers)->postJson("/api/trips/{$trip->trips_id}/generate")->assertOk();
        $this->assertNotNull($trip->days()->first()->polyline_to_end);

        $isBusy = true;
        $this->withHeaders($headers)->postJson("/api/trips/{$trip->trips_id}/hotel", [
            'custom_name' => 'Hotel Baru', 'custom_lat' => 1.1000, 'custom_lng' => 104.0000,
        ])->assertOk();

        $day = $trip->days()->with('items')->first();
        $this->assertNull($day->polyline_to_end);
        $this->assertSame([null], $day->items->pluck('polyline_to_here')->unique()->values()->all());
    }

    public function test_day_points_are_validated(): void
    {
        $owner = User::factory()->create();
        $trip = $this->readyTrip($owner, 2);
        $hotel = $this->makePlace(['type' => 'lodging', 'name' => 'Hotel Lain']);

        $this->withHeaders($this->authHeader($owner))
            ->putJson("/api/trips/{$trip->trips_id}/days/3/points", ['start' => ['places_id' => $hotel->places_id]])
            ->assertNotFound();
        $this->withHeaders($this->authHeader($owner))
            ->putJson("/api/trips/{$trip->trips_id}/days/1/points", [
                'start' => ['places_id' => $hotel->places_id, 'custom_name' => 'X', 'custom_lat' => 1.1, 'custom_lng' => 104.0],
            ])
            ->assertUnprocessable();

        $this->withHeaders($this->authHeader($owner))
            ->putJson("/api/trips/{$trip->trips_id}/days/2/points", ['start' => ['places_id' => $hotel->places_id]])
            ->assertOk()
            ->assertJsonPath('days.1.start.name', 'Hotel Lain')
            ->assertJsonPath('days.0.start.name', 'Hotel Batam');
    }

    public function test_only_the_owner_can_change_day_points(): void
    {
        $owner = User::factory()->create();
        $stranger = User::factory()->create();
        $trip = $this->readyTrip($owner, 2);
        $hotel = $this->makePlace(['type' => 'lodging', 'name' => 'Hotel Lain']);

        $this->withHeaders($this->authHeader($stranger))
            ->putJson("/api/trips/{$trip->trips_id}/days/1/points", ['start' => ['places_id' => $hotel->places_id]])
            ->assertForbidden();
    }

    public function test_changing_the_number_of_days_keeps_the_remaining_days_points(): void
    {
        $user = User::factory()->create();
        $trip = $this->readyTrip($user, 3);
        $hotel = $this->makePlace(['type' => 'lodging', 'name' => 'Hotel Hari Dua']);
        $trip->days()->where('day_number', 2)->update(['start_places_id' => $hotel->places_id]);

        $this->withHeaders($this->authHeader($user))->patchJson("/api/trips/{$trip->trips_id}", ['num_days' => 2])->assertOk();
        $this->assertSame([1, 2], $trip->days()->orderBy('day_number')->pluck('day_number')->all());
        $this->assertSame($hotel->places_id, $trip->days()->where('day_number', 2)->value('start_places_id'));

        $this->withHeaders($this->authHeader($user))->patchJson("/api/trips/{$trip->trips_id}", ['num_days' => 4])->assertOk();
        // New days start where the last day did.
        $this->assertSame($hotel->places_id, $trip->days()->where('day_number', 4)->value('start_places_id'));
    }

    // --- weights and budget pick the recommendations ---

    public function test_recommendations_follow_the_topsis_weights_not_just_distance(): void
    {
        $user = User::factory()->create();
        $trip = $this->readyTrip($user, 1);
        // One hour of visiting fits the day, two do not.
        $trip->update([
            'daily_start_time' => '09:00', 'daily_end_time' => '10:15',
            'weight_kategori' => 0, 'weight_jarak' => 0, 'weight_anggaran' => 1, 'weight_rating' => 0,
        ]);
        $category = $trip->interestCategories()->first();

        $nearExpensive = $this->makePlace(['name' => 'Dekat Mahal', 'lat' => 1.1310, 'lng' => 104.0310, 'estimated_cost_idr' => 200000, 'external_place_id' => 'gp-near']);
        $fartherCheap = $this->makePlace(['name' => 'Agak Jauh Murah', 'lat' => 1.1400, 'lng' => 104.0400, 'estimated_cost_idr' => 10000, 'external_place_id' => 'gp-cheap']);
        $nearExpensive->categories()->attach($category->categories_id);
        $fartherCheap->categories()->attach($category->categories_id);

        $this->fakeRoutes();

        $response = $this->withHeaders($this->authHeader($user))->postJson("/api/trips/{$trip->trips_id}/generate");

        $response->assertOk();
        $this->assertSame([$fartherCheap->places_id], $response->json('days.0.items.*.places_id'));
    }

    public function test_recommendations_stay_within_the_trip_budget(): void
    {
        $user = User::factory()->create();
        $trip = $this->readyTrip($user, 1);
        $trip->update(['budget_total' => 60000]);
        $category = $trip->interestCategories()->first();

        $wishlist = $this->makePlace(['name' => 'Wishlist', 'lat' => 1.1302, 'lng' => 104.0302, 'estimated_cost_idr' => 20000, 'external_place_id' => 'gp-w']);
        $trip->wishlistPlaces()->create(['places_id' => $wishlist->places_id]);
        foreach ([1, 2, 3] as $index) {
            $this->makePlace([
                'name' => "Rekomendasi {$index}", 'lat' => 1.1300 + $index / 1000, 'lng' => 104.0300,
                'estimated_cost_idr' => 30000, 'estimated_visit_minutes' => 30, 'external_place_id' => "gp-r{$index}",
            ])->categories()->attach($category->categories_id);
        }

        $this->fakeRoutes();

        $response = $this->withHeaders($this->authHeader($user))->postJson("/api/trips/{$trip->trips_id}/generate");

        $response->assertOk();
        // 60.000 - 20.000 for the wishlist leaves room for one 30.000 place.
        $items = collect($response->json('days.0.items'));
        $this->assertContains($wishlist->places_id, $items->pluck('places_id'));
        $this->assertCount(1, $items->where('source', 'recommended'));
    }

    // --- generator audit fixes ---

    public function test_a_must_visit_place_that_overflows_the_last_day_moves_to_an_earlier_day_before_recommendations(): void
    {
        $user = User::factory()->create();
        $trip = $this->readyTrip($user, 2);
        $category = $trip->interestCategories()->first();
        // Day 2 starts and ends far east, where four long must-visit places sit.
        $trip->days()->where('day_number', 2)->update([
            'start_places_id' => null, 'start_custom_name' => 'Villa Timur', 'start_lat' => 1.1300, 'start_lng' => 104.1300,
        ]);

        $east = [];
        foreach (range(1, 4) as $i) {
            $east[] = $place = $this->makePlace(['name' => "Timur {$i}", 'lat' => 1.1300 + $i * 0.0005, 'lng' => 104.1300, 'estimated_visit_minutes' => 180, 'external_place_id' => "gp-east-{$i}"]);
            $trip->wishlistPlaces()->create(['places_id' => $place->places_id]);
        }
        $west = $this->makePlace(['name' => 'Barat', 'lat' => 1.1302, 'lng' => 104.0302, 'external_place_id' => 'gp-west']);
        $trip->wishlistPlaces()->create(['places_id' => $west->places_id]);
        // Recommendations near the hotel that would fill day 1 first.
        foreach (range(1, 6) as $i) {
            $this->makePlace(['name' => "Rekomendasi {$i}", 'lat' => 1.1300 + $i * 0.0003, 'lng' => 104.0300, 'estimated_visit_minutes' => 120, 'estimated_cost_idr' => 0, 'external_place_id' => "gp-rec-{$i}"])
                ->categories()->attach($category->categories_id);
        }
        $this->fakeRoutes();

        $response = $this->withHeaders($this->authHeader($user))->postJson("/api/trips/{$trip->trips_id}/generate");

        $response->assertOk()->assertJsonPath('dropped_wishlist_places', []);
        $placeIds = collect($response->json('days'))->flatMap(fn ($day) => collect($day['items'])->pluck('places_id'));
        foreach ([...$east, $west] as $place) {
            $this->assertContains($place->places_id, $placeIds, "{$place->name} is a must-visit place");
        }
    }

    public function test_a_must_visit_place_left_out_does_not_use_up_the_budget(): void
    {
        $user = User::factory()->create();
        $trip = $this->readyTrip($user, 1);
        $trip->update(['start_date' => $this->nextSaturday(), 'budget_total' => 1000000]);
        $category = $trip->interestCategories()->first();
        $closedSaturday = $this->makePlace(['name' => 'Mahal Tutup Sabtu', 'lat' => 1.1301, 'lng' => 104.0301, 'estimated_cost_idr' => 900000, 'opening_hours' => self::hoursClosedOn([6])]);
        $trip->wishlistPlaces()->create(['places_id' => $closedSaturday->places_id]);
        $recommendation = $this->makePlace(['name' => 'Rekomendasi', 'lat' => 1.1302, 'lng' => 104.0302, 'estimated_cost_idr' => 200000]);
        $recommendation->categories()->attach($category->categories_id);
        $this->fakeRoutes();

        $response = $this->withHeaders($this->authHeader($user))->postJson("/api/trips/{$trip->trips_id}/generate");

        $response->assertOk()->assertJsonPath('closed_wishlist_places', ['Mahal Tutup Sabtu']);
        // Its 900.000 no longer counts, so the 200.000 recommendation fits.
        $this->assertContains($recommendation->places_id, collect($response->json('days.0.items'))->pluck('places_id'));
    }

    public function test_a_place_without_a_road_route_keeps_the_day_without_route_lines(): void
    {
        $user = User::factory()->create();
        $trip = $this->readyTrip($user, 1);
        $island = $this->makePlace(['name' => 'Pulau Tanpa Jalan', 'lat' => 1.1301, 'lng' => 104.0301]);
        $trip->wishlistPlaces()->create(['places_id' => $island->places_id]);
        Http::fake(['api.heigit.org/openrouteservice/*' => Http::response(['error' => ['code' => 2010, 'message' => 'Could not find routable point']], 404)]);

        $response = $this->withHeaders($this->authHeader($user))->postJson("/api/trips/{$trip->trips_id}/generate");

        $response->assertOk();
        $this->assertSame($island->places_id, $response->json('days.0.items.0.places_id'));
        $this->assertNull($response->json('days.0.items.0.polyline_to_here'));
    }

    public function test_a_route_service_failure_does_not_show_its_raw_reply(): void
    {
        $user = User::factory()->create();
        $trip = $this->readyTrip($user, 1);
        $place = $this->makePlace(['name' => 'Tempat', 'lat' => 1.1301, 'lng' => 104.0301]);
        $trip->wishlistPlaces()->create(['places_id' => $place->places_id]);
        Http::fake(['api.heigit.org/openrouteservice/*' => Http::response(['error' => 'internal key detail'], 500)]);

        $response = $this->withHeaders($this->authHeader($user))->postJson("/api/trips/{$trip->trips_id}/generate");

        $response->assertUnprocessable();
        $this->assertStringNotContainsString('internal key detail', $response->getContent());
    }

    public function test_route_calls_are_rate_limited_per_user(): void
    {
        $user = User::factory()->create();
        $trip = $this->readyTrip($user, 1);
        $headers = $this->authHeader($user);

        for ($attempt = 1; $attempt <= 10; $attempt++) {
            $this->withHeaders($headers)->putJson("/api/trips/{$trip->trips_id}/days/9/points", [])->assertNotFound();
        }

        $this->withHeaders($headers)->putJson("/api/trips/{$trip->trips_id}/days/9/points", [])->assertStatus(429);
    }

    public function test_free_places_are_still_recommended_when_the_wishlist_is_over_budget(): void
    {
        $user = User::factory()->create();
        $trip = $this->readyTrip($user, 1);
        $trip->update(['budget_total' => 10000]);
        $category = $trip->interestCategories()->first();
        $wishlist = $this->makePlace(['name' => 'Wishlist Mahal', 'lat' => 1.1301, 'lng' => 104.0301, 'estimated_cost_idr' => 50000]);
        $trip->wishlistPlaces()->create(['places_id' => $wishlist->places_id]);
        $free = $this->makePlace(['name' => 'Pantai Gratis', 'lat' => 1.1302, 'lng' => 104.0302, 'estimated_cost_idr' => 0]);
        $free->categories()->attach($category->categories_id);
        $paid = $this->makePlace(['name' => 'Berbayar', 'lat' => 1.1303, 'lng' => 104.0303, 'estimated_cost_idr' => 30000]);
        $paid->categories()->attach($category->categories_id);
        $this->fakeRoutes();

        $response = $this->withHeaders($this->authHeader($user))->postJson("/api/trips/{$trip->trips_id}/generate");

        $response->assertOk();
        $placeIds = collect($response->json('days.0.items'))->pluck('places_id');
        $this->assertContains($free->places_id, $placeIds);
        $this->assertNotContains($paid->places_id, $placeIds);
    }

    public function test_the_recommendation_budget_is_shared_across_the_days(): void
    {
        $user = User::factory()->create();
        $trip = $this->readyTrip($user, 2);
        $trip->update(['budget_total' => 60000]);
        $category = $trip->interestCategories()->first();
        foreach (range(1, 4) as $index) {
            $this->makePlace([
                'name' => "Rekomendasi {$index}", 'lat' => 1.1300 + $index / 1000, 'lng' => 104.0300,
                'estimated_cost_idr' => 30000, 'estimated_visit_minutes' => 30, 'external_place_id' => "gp-share-{$index}",
            ])->categories()->attach($category->categories_id);
        }
        $this->fakeRoutes();

        $response = $this->withHeaders($this->authHeader($user))->postJson("/api/trips/{$trip->trips_id}/generate");

        // 60.000 for two days: one 30.000 place each, not two on day 1 and none on day 2.
        $response->assertOk();
        $this->assertCount(1, $response->json('days.0.items'));
        $this->assertCount(1, $response->json('days.1.items'));
    }

    private static function minutesOf(string $clock): int
    {
        [$hour, $minute] = array_map('intval', explode(':', $clock));

        return $hour * 60 + $minute;
    }

    public function test_a_day_has_at_most_two_eateries(): void
    {
        $user = User::factory()->create();
        $trip = $this->readyTrip($user, 1);
        $category = $trip->interestCategories()->first();
        foreach (range(1, 6) as $index) {
            $this->makePlace(['name' => "Warung {$index}", 'type' => 'culinary', 'lat' => 1.1300 + $index / 1000, 'lng' => 104.0300, 'estimated_visit_minutes' => 45, 'external_place_id' => "gp-food-{$index}"])
                ->categories()->attach($category->categories_id);
        }
        $this->fakeRoutes();

        $response = $this->withHeaders($this->authHeader($user))->postJson("/api/trips/{$trip->trips_id}/generate");

        $response->assertOk();
        $this->assertCount(2, $response->json('days.0.items'));
    }

    public function test_the_trip_shows_the_planned_clock_with_lunch_at_lunch_time(): void
    {
        $user = User::factory()->create();
        $trip = $this->readyTrip($user, 1);
        $category = $trip->interestCategories()->first();
        $this->makePlace(['name' => 'Rumah Makan', 'type' => 'culinary', 'lat' => 1.1301, 'lng' => 104.0301, 'external_place_id' => 'gp-lunch'])
            ->categories()->attach($category->categories_id);
        foreach (range(1, 3) as $index) {
            $this->makePlace(['name' => "Wisata {$index}", 'lat' => 1.1300 + $index / 1000, 'lng' => 104.0310, 'estimated_visit_minutes' => 45, 'external_place_id' => "gp-sight-{$index}"])
                ->categories()->attach($category->categories_id);
        }
        $this->fakeRoutes();
        $this->withHeaders($this->authHeader($user))->postJson("/api/trips/{$trip->trips_id}/generate")->assertOk();

        $day = $this->withHeaders($this->authHeader($user))->getJson("/api/trips/{$trip->trips_id}")->assertOk()->json('days.0');

        $items = collect($day['items']);
        $starts = $items->map(fn ($item) => self::minutesOf($item['planned_start']))->all();
        $this->assertSame($starts, collect($starts)->sort()->values()->all(), 'times follow the visit order');
        $lunch = $items->firstWhere('is_lunch', true);
        $this->assertSame('Rumah Makan', $lunch['place']['name']);
        $this->assertGreaterThanOrEqual(11 * 60, self::minutesOf($lunch['planned_start']));
        $this->assertLessThanOrEqual(13 * 60 + 30, self::minutesOf($lunch['planned_start']));
        $this->assertNotNull($day['planned_end']);
    }

    public function test_a_day_without_an_eatery_keeps_an_hour_free_at_lunch_time(): void
    {
        $user = User::factory()->create();
        $trip = $this->readyTrip($user, 1);
        $category = $trip->interestCategories()->first();
        foreach (range(1, 10) as $index) {
            $this->makePlace(['name' => "Wisata {$index}", 'lat' => 1.1300 + $index / 2000, 'lng' => 104.0300, 'estimated_visit_minutes' => 60, 'external_place_id' => "gp-sight-{$index}"])
                ->categories()->attach($category->categories_id);
        }
        $this->fakeRoutes();
        $this->withHeaders($this->authHeader($user))->postJson("/api/trips/{$trip->trips_id}/generate")->assertOk();

        $day = $this->withHeaders($this->authHeader($user))->getJson("/api/trips/{$trip->trips_id}")->assertOk()->json('days.0');
        $items = collect($day['items']);
        $this->assertGreaterThanOrEqual(11 * 60, self::minutesOf($day['planned_lunch_break']));
        $this->assertLessThanOrEqual(13 * 60 + 30, self::minutesOf($day['planned_lunch_break']));

        $freeAtLunch = false;
        foreach ($items->values() as $index => $item) {
            $next = $items->values()[$index + 1] ?? null;
            $endsAt = self::minutesOf($item['planned_start']) + $item['place']['estimated_visit_minutes'];
            if ($next !== null && self::minutesOf($next['planned_start']) - $endsAt >= 60 && $endsAt <= 13 * 60 + 30 && $endsAt >= 10 * 60 + 30) {
                $freeAtLunch = true;
            }
        }
        $this->assertTrue($freeAtLunch, 'an hour around lunch is left free');
    }

    public function test_a_day_starting_at_half_past_twelve_still_gets_lunch(): void
    {
        $user = User::factory()->create();
        $trip = $this->readyTrip($user, 1);
        $trip->update(['daily_start_time' => '12:30']);
        $category = $trip->interestCategories()->first();
        $this->makePlace(['name' => 'Rumah Makan', 'type' => 'culinary', 'lat' => 1.1301, 'lng' => 104.0301, 'external_place_id' => 'gp-lunch'])
            ->categories()->attach($category->categories_id);
        $this->fakeRoutes();
        $this->withHeaders($this->authHeader($user))->postJson("/api/trips/{$trip->trips_id}/generate")->assertOk();

        $items = collect($this->withHeaders($this->authHeader($user))->getJson("/api/trips/{$trip->trips_id}")->assertOk()->json('days.0.items'));

        $this->assertTrue($items->firstWhere('place.name', 'Rumah Makan')['is_lunch']);
    }

    public function test_an_edit_saved_while_the_itinerary_is_built_wins_over_the_stale_plan(): void
    {
        $user = User::factory()->create();
        $trip = $this->readyTrip($user);
        $this->makePlace(['name' => 'Pantai', 'lat' => 1.131, 'lng' => 104.031]);
        // The road request is where the user's edit slips in.
        Http::fake(['api.heigit.org/openrouteservice/*' => function ($request) use ($trip) {
            Trip::whereKey($trip->trips_id)->update(['start_date' => now()->addMonth()->toDateString()]);

            return Http::response(self::orsRoute(count($request['coordinates'])));
        }]);

        $this->withHeaders($this->authHeader($user))->postJson("/api/trips/{$trip->trips_id}/generate")
            ->assertUnprocessable()->assertJsonValidationErrors('trip');

        $this->assertDatabaseCount('itinerary_items', 0);
    }

    public function test_a_database_error_is_not_shown_to_the_user(): void
    {
        config(['app.debug' => false]);
        $user = User::factory()->create();
        $trip = $this->readyTrip($user);
        $error = new QueryException('pgsql', 'select * from rahasia', [], new Exception('host 127.0.0.1'));
        $this->partialMock(ItineraryGenerator::class, fn ($mock) => $mock->shouldReceive('generate')->andThrow($error));
        $this->partialMock(HotelRecommender::class, fn ($mock) => $mock->shouldReceive('topThree')->andThrow($error));

        $responses = [
            $this->withHeaders($this->authHeader($user))->postJson("/api/trips/{$trip->trips_id}/generate"),
            $this->withHeaders($this->authHeader($user))->getJson("/api/trips/{$trip->trips_id}/hotel-options"),
        ];

        foreach ($responses as $response) {
            $response->assertServerError();
            $this->assertStringNotContainsString('rahasia', $response->getContent());
        }
    }

    public function test_hotel_options_ignore_a_wishlist_place_the_admin_deleted(): void
    {
        $user = User::factory()->create();
        $trip = $this->makeTrip($user, ['weight_kategori' => 0, 'weight_jarak' => 1, 'weight_anggaran' => 0, 'weight_rating' => 0]);
        $near = $this->makePlace(['name' => 'Dekat', 'lat' => 1.13, 'lng' => 104.03]);
        $deleted = $this->makePlace(['name' => 'Dihapus', 'lat' => 0.80, 'lng' => 104.40]);
        foreach ([$near, $deleted] as $place) {
            $trip->wishlistPlaces()->create(['places_id' => $place->places_id]);
        }
        $deleted->delete();
        $this->makePlace(['type' => 'lodging', 'name' => 'Hotel Dekat', 'lat' => 1.131, 'lng' => 104.031]);
        $this->makePlace(['type' => 'lodging', 'name' => 'Hotel Tengah', 'lat' => 0.965, 'lng' => 104.215]);

        $this->withHeaders($this->authHeader($user))->getJson("/api/trips/{$trip->trips_id}/hotel-options")
            ->assertOk()->assertJsonPath('data.0.name', 'Hotel Dekat');
    }
}
