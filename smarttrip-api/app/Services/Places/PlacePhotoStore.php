<?php

namespace App\Services\Places;

use App\Models\Place;
use App\Models\PlacePhoto;
use GdImage;
use GuzzleHttp\Exception\TransferException;
use GuzzleHttp\Psr7\Uri;
use GuzzleHttp\Psr7\UriResolver;
use Illuminate\Http\Client\ConnectionException;
use Illuminate\Http\Client\Response;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use RuntimeException;
use Symfony\Component\HttpFoundation\IpUtils;

/**
 * Place photos live on this server's public disk (PRD Section 2: local
 * files, no hotlinking). Every photo is re-encoded as a JPEG at most 1600 px
 * on its longest side, enough for the app's hero, and the first photo by
 * sort_order is mirrored into places.photo_url for the catalog cards. Both
 * columns hold the public-disk path; the models turn it into a URL.
 */
class PlacePhotoStore
{
    private const DISK = 'public';

    private const MAX_EDGE = 1600;

    private const JPEG_QUALITY = 82;

    private const MAX_DOWNLOAD_BYTES = 15 * 1024 * 1024;

    // GD holds 4 bytes a pixel while decoding; 40 MP is about 160 MB, a small PNG can claim far more.
    private const MAX_PIXELS = 40_000_000;

    private const MAX_REDIRECTS = 3;

    private const TOO_BIG_MESSAGE = 'Gambar lebih dari 15 MB, pilih ukuran yang lebih kecil.';

    /**
     * Wikimedia and other image hosts throttle requests whose User-Agent has
     * no way to contact the operator.
     */
    private const USER_AGENT = 'SmartTripBatam/1.0 (+https://github.com/OcatZ0/SmartTrip-PBLTRPL301)';

    public function storeUpload(Place $place, UploadedFile $file): PlacePhoto
    {
        return $this->save($place, (string) file_get_contents($file->getRealPath()));
    }

    /**
     * A photo the admin found on Google Images, picked from the search
     * results or pasted as a link.
     */
    public function storeFromLink(Place $place, string $imageUrl): PlacePhoto
    {
        $url = $imageUrl;

        // Redirects are followed by hand: every hop is checked and pinned to the address that was checked.
        for ($hop = 0; ; $hop++) {
            $response = $this->download($url);
            if (! $response->redirect()) {
                break;
            }
            if ($hop >= self::MAX_REDIRECTS) {
                throw new RuntimeException('Alamat gambar dialihkan terlalu banyak kali.');
            }
            $url = (string) UriResolver::resolve(new Uri($url), new Uri($response->header('Location')));
        }

        if ($response->failed()) {
            throw new RuntimeException('Gambar tidak bisa diunduh ('.$response->status().'). Pastikan alamatnya mengarah langsung ke file gambar.');
        }

        $bytes = $response->body();
        if (strlen($bytes) > self::MAX_DOWNLOAD_BYTES) {
            throw new RuntimeException(self::TOO_BIG_MESSAGE);
        }

        return $this->save($place, $bytes);
    }

    private function download(string $url): Response
    {
        $address = $this->assertPublicUrl($url);
        $parts = parse_url($url);
        $port = $parts['port'] ?? (strtolower($parts['scheme']) === 'https' ? 443 : 80);
        $pinnedIp = str_contains($address, ':') ? "[{$address}]" : $address;
        $host = trim($parts['host'], '[]');

        try {
            // Up to nine photos in one request, which nginx ends after 120 seconds.
            return Http::connectTimeout(5)->timeout(10)
                ->withHeaders(['User-Agent' => self::USER_AGENT])
                ->withOptions([
                    'allow_redirects' => false,
                    // Connects to the address checked above, not to a second DNS answer (DNS rebinding).
                    'curl' => [CURLOPT_RESOLVE => ["{$host}:{$port}:{$pinnedIp}"]],
                    // Stops a huge file while it downloads instead of after it filled the memory.
                    'progress' => function ($total, $downloaded) {
                        if ($total > self::MAX_DOWNLOAD_BYTES || $downloaded > self::MAX_DOWNLOAD_BYTES) {
                            throw new RuntimeException(self::TOO_BIG_MESSAGE);
                        }
                    },
                ])
                ->get($url);
        } catch (ConnectionException $exception) {
            throw new RuntimeException('Gambar tidak bisa diunduh dari alamat itu. Pastikan alamatnya mengarah langsung ke file gambar.', 0, $exception);
        } catch (TransferException $exception) {
            // The progress callback above aborted the download.
            throw new RuntimeException(self::TOO_BIG_MESSAGE, 0, $exception);
        }
    }

    /**
     * Moves [photo] to the front. sort_order is unique per place and
     * unsigned, so the others are parked above the current range first.
     */
    public function makePrimary(PlacePhoto $photo): void
    {
        DB::transaction(function () use ($photo) {
            $place = $photo->place;
            $ordered = $place->photos()->orderBy('sort_order')->get()
                ->sortBy(fn (PlacePhoto $other) => $other->is($photo) ? -1 : $other->sort_order)
                ->values();

            $offset = (int) $place->photos()->max('sort_order') + 1;
            $place->photos()->increment('sort_order', $offset);

            // A query update: the loaded models still hold the pre-increment
            // value and Eloquent would skip an "unchanged" sort_order.
            foreach ($ordered as $index => $other) {
                PlacePhoto::whereKey($other->getKey())->update(['sort_order' => $index]);
            }

            $this->syncThumbnail($place);
        });
    }

    public function delete(PlacePhoto $photo): void
    {
        $place = $photo->place;
        $path = $photo->getRawOriginal('photo_url');

        $photo->delete();
        // Links to other sites (seeded rows) have no file here.
        if (PlacePhoto::isStoredHere($path)) {
            Storage::disk(self::DISK)->delete($path);
        }

        $this->syncThumbnail($place);
    }

    private function save(Place $place, string $bytes): PlacePhoto
    {
        $jpeg = $this->toJpeg($bytes);
        $path = "place-photos/{$place->places_id}/".Str::uuid().'.jpg';
        Storage::disk(self::DISK)->put($path, $jpeg);

        $photo = $place->photos()->create([
            'photo_url' => $path,
            'sort_order' => ((int) $place->photos()->max('sort_order')) + ($place->photos()->exists() ? 1 : 0),
        ]);

        $this->syncThumbnail($place);

        return $photo;
    }

    private function toJpeg(string $bytes): string
    {
        $size = @getimagesizefromstring($bytes);
        if ($size !== false && $size[0] * $size[1] > self::MAX_PIXELS) {
            throw new RuntimeException('Resolusi gambar terlalu besar, pilih gambar yang lebih kecil.');
        }

        $source = @imagecreatefromstring($bytes);
        if (! $source instanceof GdImage) {
            throw new RuntimeException('File bukan gambar JPG, PNG, atau WebP yang bisa dibaca.');
        }

        [$width, $height] = [imagesx($source), imagesy($source)];
        $scale = min(1, self::MAX_EDGE / max($width, $height));
        $targetWidth = max(1, (int) round($width * $scale));
        $targetHeight = max(1, (int) round($height * $scale));

        // White background, so transparent PNG areas do not turn black.
        $canvas = imagecreatetruecolor($targetWidth, $targetHeight);
        imagefill($canvas, 0, 0, imagecolorallocate($canvas, 255, 255, 255));
        imagecopyresampled($canvas, $source, 0, 0, 0, 0, $targetWidth, $targetHeight, $width, $height);

        ob_start();
        imagejpeg($canvas, null, self::JPEG_QUALITY);

        return (string) ob_get_clean();
    }

    /**
     * The server fetches an admin-typed URL, so it must never reach this
     * machine or the internal network (checked again on every redirect).
     * IPv4 and IPv6 answers are both checked; returns the address to connect to.
     */
    private function assertPublicUrl(string $url): string
    {
        $parts = parse_url($url);
        $scheme = strtolower($parts['scheme'] ?? '');
        $host = trim($parts['host'] ?? '', '[]');

        if (! in_array($scheme, ['http', 'https'], true) || $host === '') {
            throw new RuntimeException('Alamat gambar harus diawali http:// atau https://.');
        }

        $ips = filter_var($host, FILTER_VALIDATE_IP) ? [$host] : [
            ...(gethostbynamel($host) ?: []),
            ...array_column(@dns_get_record($host, DNS_AAAA) ?: [], 'ipv6'),
        ];
        if ($ips === []) {
            throw new RuntimeException('Alamat gambar tidak ditemukan. Periksa lagi tautannya.');
        }

        foreach ($ips as $address) {
            // PHP's flags let carrier-grade NAT (e.g. Tailscale) and NAT64 through.
            if (! filter_var($address, FILTER_VALIDATE_IP, FILTER_FLAG_NO_PRIV_RANGE | FILTER_FLAG_NO_RES_RANGE)
                || IpUtils::checkIp($address, ['100.64.0.0/10', '64:ff9b::/96'])) {
                throw new RuntimeException('Alamat gambar harus dari internet, bukan jaringan lokal.');
            }
        }

        return $ips[0];
    }

    private function syncThumbnail(Place $place): void
    {
        // toBase(): the raw path, not the URL the model accessor builds.
        $first = $place->photos()->orderBy('sort_order')->toBase()->value('photo_url');

        if ($place->getRawOriginal('photo_url') !== $first) {
            $place->update(['photo_url' => $first]);
        }
    }
}
