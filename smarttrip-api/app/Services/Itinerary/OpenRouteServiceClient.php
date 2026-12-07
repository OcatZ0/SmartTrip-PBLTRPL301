<?php

namespace App\Services\Itinerary;

use App\Services\ApiUsage;
use Illuminate\Http\Client\ConnectionException;
use Illuminate\Http\Client\PendingRequest;
use Illuminate\Http\Client\Pool;
use Illuminate\Http\Client\Response;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\RateLimiter;
use RuntimeException;
use Throwable;

/**
 * Road routing for design spec Section 7 langkah 6e, replacing the Google
 * Routes API (2026-10-13: the Google project could not enable billing).
 * OpenRouteService's free Standard plan allows 2,000 directions a day
 * without a credit card. One call per day: hotel -> stop 1 -> ... -> hotel,
 * and each leg is stored on its destination stop as polyline_to_here.
 *
 * ORS returns one geometry for the whole route plus the index of every
 * waypoint inside it (way_points), so the legs are cut out of it here.
 */
class OpenRouteServiceClient
{
    // api.openrouteservice.org answers 410 since 2026-11-24 (moved to api.heigit.org).
    private const ENDPOINT = 'https://api.heigit.org/openrouteservice/v2/directions/driving-car/geojson';

    // A generate asks once per day in one request; a slow answer must not hold it for minutes.
    private const TIMEOUT_SECONDS = 10;

    // The free plan allows 40 a minute for the whole server; a little room is left for clock drift.
    private const CALLS_PER_MINUTE = 38;

    private const BUSY_MESSAGE = 'Layanan rute sedang ramai, coba lagi dalam 1 menit.';

    // Days are routed together, a few at a time, so a 30-day trip stays well under nginx's 120 s.
    private const CONCURRENT_CALLS = 6;

    /**
     * @param  array<int, array{lat: float, lng: float}>  $waypoints  urut: titik awal ... titik akhir, minimal 2
     * @return array<int, array{duration_seconds: int, polyline: string}> satu entri per leg (n-1 leg buat n waypoint)
     */
    public function computeRoute(array $waypoints): array
    {
        $legs = $this->computeRoutes([$waypoints])[0];
        if ($legs instanceof RuntimeException) {
            throw $legs;
        }

        return $legs;
    }

    /**
     * Several routes at once, e.g. one per day of a trip.
     *
     * @param  array<int|string, array<int, array{lat: float, lng: float}>>  $waypointLists
     * @return array<int|string, array<int, array{duration_seconds: int, polyline: string}>|RuntimeException> keyed as given; a route that failed holds its error
     */
    public function computeRoutes(array $waypointLists): array
    {
        foreach ($waypointLists as $waypoints) {
            if (count($waypoints) < 2) {
                throw new RuntimeException('computeRoute butuh minimal 2 waypoint.');
            }
        }

        if ($waypointLists === []) {
            return [];
        }

        // Counted here, not per request: one long trip asks once per day.
        if (RateLimiter::remaining('openrouteservice', self::CALLS_PER_MINUTE) < count($waypointLists)) {
            Log::warning('OpenRouteService minute quota used up on our side');

            return array_map(fn () => new RuntimeException(self::BUSY_MESSAGE), $waypointLists);
        }
        RateLimiter::increment('openrouteservice', 60, count($waypointLists));

        $responses = Http::pool(fn (Pool $pool) => array_map(
            fn ($key) => $this->request($pool->as((string) $key))->post(self::ENDPOINT, [
                // ORS takes [lng, lat], the reverse of everything else here.
                'coordinates' => array_map(fn (array $point) => [$point['lng'], $point['lat']], $waypointLists[$key]),
            ]),
            array_keys($waypointLists),
        ), self::CONCURRENT_CALLS);

        $routes = [];
        foreach (array_keys($waypointLists) as $key) {
            try {
                $routes[$key] = $this->legs($responses[(string) $key]);
            } catch (RuntimeException $exception) {
                $routes[$key] = $exception;
            }
        }

        return $routes;
    }

    private function request(PendingRequest $request): PendingRequest
    {
        // OpenSSL 3.5 sends a post-quantum key share by default; the
        // larger TLS 1.3 hello is dropped on the path from the VM's
        // network to Heidelberg, so the handshake times out.
        // shortcut: classic curves only for this host, drop when that path passes MLKEM hellos.
        return $request->withOptions(['curl' => [CURLOPT_SSL_EC_CURVES => 'X25519:prime256v1']])
            ->withHeaders([
                'Authorization' => (string) config('services.openrouteservice.api_key'),
                'Content-Type' => 'application/json',
            ])
            ->timeout(self::TIMEOUT_SECONDS);
    }

    /**
     * @return array<int, array{duration_seconds: int, polyline: string}>
     */
    private function legs(Response|Throwable $response): array
    {
        if ($response instanceof ConnectionException) {
            Log::error('OpenRouteService unreachable', ['error' => $response->getMessage()]);

            throw new RuntimeException('Layanan rute tidak bisa dihubungi, coba lagi sebentar lagi.', 0, $response);
        }

        if ($response instanceof Throwable) {
            Log::error('OpenRouteService request failed', ['error' => $response->getMessage()]);

            throw new RuntimeException('Layanan rute sedang bermasalah, coba lagi sebentar lagi.', 0, $response);
        }

        // Counted for the dashboard's API quota; a 429 was refused, not used.
        if ($response->status() !== 429) {
            ApiUsage::record(ApiUsage::OPENROUTESERVICE);
        }

        // 404: a point is too far from any road (an island, a pin in the sea)
        // or there is no road between two points. The day is kept without
        // road routes, which the app draws as straight lines.
        if ($response->status() === 404) {
            Log::warning('OpenRouteService found no route', ['body' => $response->body()]);

            return [];
        }

        // The free plan's 40 a minute is shared by the whole server, and a
        // long trip asks once per day.
        if ($response->status() === 429) {
            Log::warning('OpenRouteService rate limit reached');

            throw new RuntimeException(self::BUSY_MESSAGE);
        }

        if ($response->failed()) {
            Log::error('OpenRouteService failed', ['status' => $response->status(), 'body' => $response->body()]);

            throw new RuntimeException('Layanan rute sedang bermasalah, coba lagi sebentar lagi.');
        }

        $route = $response->json('features.0');
        $coordinates = $route['geometry']['coordinates'] ?? [];
        $segments = $route['properties']['segments'] ?? [];
        $wayPoints = $route['properties']['way_points'] ?? [];

        $legs = [];
        foreach ($segments as $segmentIndex => $segment) {
            $from = $wayPoints[$segmentIndex] ?? null;
            $to = $wayPoints[$segmentIndex + 1] ?? null;
            $legCoordinates = $from === null || $to === null ? [] : array_slice($coordinates, $from, $to - $from + 1);

            $legs[] = [
                'duration_seconds' => (int) round($segment['duration'] ?? 0),
                'polyline' => EncodedPolyline::encode(array_map(
                    fn (array $coordinate) => ['lat' => (float) $coordinate[1], 'lng' => (float) $coordinate[0]],
                    $legCoordinates
                )),
            ];
        }

        return $legs;
    }
}
