<?php

namespace Tests\Feature;

use App\Services\Itinerary\EncodedPolyline;
use App\Services\Itinerary\OpenRouteServiceClient;
use Illuminate\Http\Client\ConnectionException;
use Illuminate\Http\Client\Request;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\RateLimiter;
use RuntimeException;
use Tests\TestCase;

class OpenRouteServiceClientTest extends TestCase
{
    public function test_it_sends_lng_lat_pairs_and_cuts_one_leg_per_segment(): void
    {
        config(['services.openrouteservice.api_key' => 'ors-test-key']);
        Http::fake([
            'api.heigit.org/openrouteservice/*' => Http::response(['features' => [[
                'geometry' => ['type' => 'LineString', 'coordinates' => [
                    [104.00, 1.10], [104.01, 1.11], [104.02, 1.12], [104.03, 1.13], [104.00, 1.10],
                ]],
                'properties' => [
                    'segments' => [['duration' => 300.4], ['duration' => 899.6]],
                    'way_points' => [0, 2, 4],
                ],
            ]]]),
        ]);

        $legs = (new OpenRouteServiceClient)->computeRoute([
            ['lat' => 1.10, 'lng' => 104.00],
            ['lat' => 1.12, 'lng' => 104.02],
            ['lat' => 1.10, 'lng' => 104.00],
        ]);

        Http::assertSent(fn (Request $request) => $request->hasHeader('Authorization', 'ors-test-key')
            && $request['coordinates'] === [[104.00, 1.10], [104.02, 1.12], [104.00, 1.10]]);

        $this->assertCount(2, $legs);
        $this->assertSame(300, $legs[0]['duration_seconds']);
        $this->assertSame(900, $legs[1]['duration_seconds']);
        $this->assertSame(EncodedPolyline::encode([
            ['lat' => 1.10, 'lng' => 104.00], ['lat' => 1.11, 'lng' => 104.01], ['lat' => 1.12, 'lng' => 104.02],
        ]), $legs[0]['polyline']);
        $this->assertSame(EncodedPolyline::encode([
            ['lat' => 1.12, 'lng' => 104.02], ['lat' => 1.13, 'lng' => 104.03], ['lat' => 1.10, 'lng' => 104.00],
        ]), $legs[1]['polyline']);
    }

    public function test_an_error_response_becomes_a_runtime_exception(): void
    {
        Http::fake(['api.heigit.org/openrouteservice/*' => Http::response(['error' => 'quota'], 403)]);

        $this->expectException(RuntimeException::class);

        (new OpenRouteServiceClient)->computeRoute([['lat' => 1.1, 'lng' => 104.0], ['lat' => 1.2, 'lng' => 104.1]]);
    }

    public function test_a_timeout_becomes_a_runtime_exception(): void
    {
        Http::fake(['api.heigit.org/openrouteservice/*' => fn () => throw new ConnectionException('timed out')]);

        $this->expectException(RuntimeException::class);

        (new OpenRouteServiceClient)->computeRoute([['lat' => 1.1, 'lng' => 104.0], ['lat' => 1.2, 'lng' => 104.1]]);
    }

    public function test_the_shared_rate_limit_gives_a_clear_message(): void
    {
        Http::fake(['api.heigit.org/openrouteservice/*' => Http::response(['error' => 'Rate Limit Exceeded'], 429)]);

        $this->expectExceptionMessage('Layanan rute sedang ramai, coba lagi dalam 1 menit.');

        (new OpenRouteServiceClient)->computeRoute([['lat' => 1.1, 'lng' => 104.0], ['lat' => 1.2, 'lng' => 104.1]]);
    }

    public function test_calls_past_the_servers_minute_quota_are_refused_without_asking(): void
    {
        Http::fake(['api.heigit.org/openrouteservice/*' => Http::response(['error' => 'unused'], 500)]);
        for ($call = 0; $call < 38; $call++) {
            RateLimiter::hit('openrouteservice', 60);
        }

        $this->expectExceptionMessage('Layanan rute sedang ramai, coba lagi dalam 1 menit.');

        try {
            (new OpenRouteServiceClient)->computeRoute([['lat' => 1.1, 'lng' => 104.0], ['lat' => 1.2, 'lng' => 104.1]]);
        } finally {
            Http::assertNothingSent();
        }
    }

    public function test_several_routes_go_out_together_and_keep_their_keys(): void
    {
        Http::fake(function ($request) {
            $first = $request->data()['coordinates'][0][1];

            return $first === 1.5
                ? Http::response(['error' => 'no route'], 404)
                : Http::response(['features' => [['geometry' => ['coordinates' => [[104.0, $first], [104.1, 1.2]]],
                    'properties' => ['segments' => [['duration' => 60]], 'way_points' => [0, 1]]]]]);
        });

        $routes = (new OpenRouteServiceClient)->computeRoutes([
            3 => [['lat' => 1.1, 'lng' => 104.0], ['lat' => 1.2, 'lng' => 104.1]],
            7 => [['lat' => 1.5, 'lng' => 104.0], ['lat' => 1.2, 'lng' => 104.1]],
        ]);

        $this->assertSame([3, 7], array_keys($routes));
        $this->assertCount(1, $routes[3]);
        $this->assertSame([], $routes[7]);
        Http::assertSentCount(2);
    }

    public function test_a_batch_larger_than_the_quota_left_is_refused_without_asking(): void
    {
        Http::fake();
        for ($call = 0; $call < 37; $call++) {
            RateLimiter::hit('openrouteservice', 60);
        }

        $routes = (new OpenRouteServiceClient)->computeRoutes([
            [['lat' => 1.1, 'lng' => 104.0], ['lat' => 1.2, 'lng' => 104.1]],
            [['lat' => 1.3, 'lng' => 104.0], ['lat' => 1.2, 'lng' => 104.1]],
        ]);

        $this->assertContainsOnlyInstancesOf(RuntimeException::class, $routes);
        Http::assertNothingSent();
    }
}
