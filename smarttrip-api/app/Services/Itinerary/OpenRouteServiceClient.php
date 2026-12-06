<?php

namespace App\Services\Itinerary;

use App\Services\ApiUsage;
use Illuminate\Http\Client\ConnectionException;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;
use RuntimeException;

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

    private const TIMEOUT_SECONDS = 30;

    /**
     * @param  array<int, array{lat: float, lng: float}>  $waypoints  urut: titik awal ... titik akhir, minimal 2
     * @return array<int, array{duration_seconds: int, polyline: string}> satu entri per leg (n-1 leg buat n waypoint)
     */
    public function computeRoute(array $waypoints): array
    {
        if (count($waypoints) < 2) {
            throw new RuntimeException('computeRoute butuh minimal 2 waypoint.');
        }

        try {
            // OpenSSL 3.5 sends a post-quantum key share by default; the
            // larger TLS 1.3 hello is dropped on the path from the VM's
            // network to Heidelberg, so the handshake times out.
            // shortcut: classic curves only for this host, drop when that path passes MLKEM hellos.
            $response = Http::withOptions(['curl' => [CURLOPT_SSL_EC_CURVES => 'X25519:prime256v1']])->withHeaders([
                'Authorization' => (string) config('services.openrouteservice.api_key'),
                'Content-Type' => 'application/json',
            ])
                ->timeout(self::TIMEOUT_SECONDS)
                ->post(self::ENDPOINT, [
                    // ORS takes [lng, lat], the reverse of everything else here.
                    'coordinates' => array_map(fn (array $point) => [$point['lng'], $point['lat']], $waypoints),
                ]);
        } catch (ConnectionException $exception) {
            Log::error('OpenRouteService unreachable', ['error' => $exception->getMessage()]);

            throw new RuntimeException('Layanan rute tidak bisa dihubungi, coba lagi sebentar lagi.', 0, $exception);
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

            throw new RuntimeException('Layanan rute sedang ramai, coba lagi dalam 1 menit.');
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
