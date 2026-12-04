# Lingkungan Deployment SmartTrip Batam

Dokumen ini mencatat server produksi dan cara men-deploy backend. Password, isi `.env`, dan
key tidak pernah ditulis di sini.

## Server produksi

| Aspek | Nilai |
|---|---|
| URL | https://smarttrips.my.id (API: https://smarttrips.my.id/api) |
| Server | VM Linux `smarttrips-batam` |
| SSH | `ssh -p 22001 smarttrips@38.84.154.14` |
| User SSH | `smarttrips` (login password diizinkan hanya untuk user ini; `root` hanya dengan key) |
| Folder aplikasi | `/var/www/smarttrips`, repository di `/var/www/smarttrips/repo` |
| Web server | nginx 443 → 127.0.0.1:8080 → PHP-FPM, opcache dengan `validate_timestamps` aktif |
| Database | PostgreSQL 17 lokal di 127.0.0.1:5432, database `smarttrip_batam`, tidak terbuka ke jaringan |
| Konfigurasi | `smarttrip-api/.env` di server, tidak ikut repository |

### Role database

| Role | Dipakai untuk |
|---|---|
| `smarttrip` | Pemilik database. Koneksi default Laravel: `artisan migrate`, perintah console, dan queue worker |
| `admin` | Request ke `/admin` (dipilih middleware `UseActorDatabaseConnection`) |
| `wisatawan` | Request ke `/api` dan `/auth` |
| `smarttrip_backup` | `pg_dump`, hanya punya `pg_read_all_data` |

Role `admin` tidak bisa membaca tabel `trips` secara langsung; kode admin membacanya lewat view
`v_trips_admin`.

### IP asli pengguna

Laravel tidak memakai TrustProxies. IP asli pengguna sampai ke `$request->ip()` karena kedua hop
nginx memakai `set_real_ip_from`. Jangan menghapus baris `real_ip` di konfigurasi nginx: tanpa
itu semua pengguna terbaca dengan satu IP yang sama, sehingga rate limit per IP (login, email
auth, rute) memblokir semua orang sekaligus.

## Cara deploy backend

Push ke GitHub **tidak** men-deploy otomatis. Deploy dilakukan manual lewat SSH:

```bash
ssh -p 22001 smarttrips@38.84.154.14
cd /var/www/smarttrips/repo && git pull --ff-only origin master
cd smarttrip-api && php artisan config:cache && php artisan route:cache
```

`config:cache` dan `route:cache` wajib dijalankan setiap kali deploy, karena produksi membaca
config dan route dari cache. PHP-FPM tidak perlu di-reload.

Langkah tambahan, hanya bila commit yang di-deploy membutuhkannya:

| Bila commit berisi | Jalankan |
|---|---|
| Migration baru | `php artisan migrate --force`, lalu GRANT tabel baru ke role `admin` atau `wisatawan` |
| `composer.lock` berubah | `composer install --no-dev` |
| Aset admin panel (Vite) berubah | `npm ci && npm run build` |
| Kode job antrean berubah | `php artisan queue:restart` |

Tabel baru tanpa GRANT hanya gagal di produksi, karena di lokal semua request biasanya berjalan
dengan satu user database. Contohnya, event login dari aplikasi mobile sempat tidak tercatat sampai
role `wisatawan` diberi `INSERT` dan `SELECT (id)` pada `activity_log` (Laravel menyimpan dengan
`INSERT ... RETURNING id`).

## Queue worker

Antrean (`QUEUE_CONNECTION=database`) hanya dipakai oleh job `RunPlaceDiscovery`, yaitu Discovery
tempat baru dari admin panel. Tanpa worker yang berjalan, Discovery tetap berstatus "queued".
Cara worker dijalankan di VM ini (service atau cron) belum dicatat dan perlu diperiksa.

## Backup

Backup database masih dibuat manual dengan `pg_dump` oleh role `smarttrip_backup`, dan disimpan di
`/var/backups/` pada VM. Contohnya `smarttrip_batam-before-user3-cleanup-20261202-0911.dump`.

## Aplikasi mobile

Aplikasi mobile tidak ikut proses deploy di atas. Alamat API bawaan ada di
`smarttrip-mobile/lib/core/config/app_config.dart` (`https://smarttrips.my.id/api`) dan dapat
diganti saat build dengan `--dart-define=API_BASE_URL=...`. Perubahan Flutter baru sampai ke
pengguna setelah APK di-build ulang dan dibagikan.
