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

Role `admin` dan `wisatawan` memakai `statement_timeout = 30s` (`ALTER ROLE ... SET`), jadi satu
query yang macet tidak menahan worker PHP. `smarttrip` tidak dibatasi karena dipakai migration dan
queue.

Role `admin` tidak bisa membaca tabel `trips` secara langsung; kode admin membacanya lewat view
`v_trips_admin`.

Hak pada tabel `users` diberikan per kolom:

- `wisatawan` hanya boleh UPDATE `name`, `password`, `email_verified_at`, `google_id`, keempat
  `default_weight_*`, dan keempat `default_rating_*` (migration-nya memberi GRANT sendiri), sehingga
  `role` dan `email` tidak dapat diubah dari API.
- `wisatawan` hanya boleh INSERT `name`, `email`, `password`, `email_verified_at`, dan `google_id`, sehingga
  akun admin tidak dapat dibuat dari API.
- Trigger menolak `wisatawan` yang mengubah password akun admin atau menulis token reset untuk email
  admin, dan menolak `admin` yang mengubah password wisatawan. Admin mengatur ulang password lewat panel
  (`/admin/reset-password`), bukan lewat aplikasi.
- `admin` boleh SELECT semua kolom kecuali `google_id`. Karena `select *` ditolak, model `User`
  membaca kolom satu per satu di koneksi admin (`User::ADMIN_COLUMNS`).
- `admin` tidak punya DELETE pada `places` dan `categories`; keduanya memakai soft delete.

Bila menambah kolom ke `users`, tambahkan juga GRANT kolomnya dan, bila admin perlu membacanya,
`User::ADMIN_COLUMNS`.

### IP asli pengguna

Laravel tidak memakai TrustProxies. IP asli pengguna sampai ke `$request->ip()` karena kedua hop
nginx memakai `set_real_ip_from`. Jangan menghapus baris `real_ip` di konfigurasi nginx: tanpa
itu semua pengguna terbaca dengan satu IP yang sama, sehingga rate limit per IP (login, email
auth, rute) memblokir semua orang sekaligus.

## Cara deploy backend

Push ke GitHub **tidak** men-deploy otomatis. Setelah push ke `master`, jalankan di VM:

```bash
ssh -p 22001 smarttrips@38.84.154.14
sudo smarttrips-deploy
```

Script `/usr/local/sbin/smarttrips-deploy` (milik root, tidak ada di repository) menjalankan
`git pull --ff-only`, `composer install --no-dev`, `npm ci && npm run build`, `migrate --force`,
`optimize`, `queue:restart`, mengembalikan izin file, me-reload PHP-FPM, lalu mencetak status HTTP
`/up` dan `/api/categories`. Semua langkah berjalan sebagai `smarttrips` dengan umask 002.

PHP-FPM berjalan sebagai `www-data`, yang hanya boleh menulis ke `storage` dan `bootstrap/cache`.
Karena umask 002, file baru dari `git pull`, `composer` atau `npm` bisa ditulis group `www-data`;
script deploy menutupnya lagi dengan `chmod -R g-w` lalu `chmod -R g+w storage bootstrap/cache`.
Jangan memberi group write ke seluruh repository: bug penulisan file di PHP bisa menjadi eksekusi
kode. Bila menjalankan `php artisan` manual, pakai
`sudo -u smarttrips sh -c 'umask 002; php artisan ...'`, supaya file di `storage/` tetap bisa
ditulis web.

Batas upload ada di `/etc/php/8.4/fpm/pool.d/www.conf` (`upload_max_filesize = 8M`,
`post_max_size = 12M`), sesuai batas foto admin 8 MB dan `client_max_body_size 12m` di nginx.

Setelah migration yang membuat tabel baru, berikan GRANT ke role `admin` atau `wisatawan` sesuai
kebutuhan (script deploy tidak melakukannya).

Tabel baru tanpa GRANT hanya gagal di produksi, karena di lokal semua request biasanya berjalan
dengan satu user database. Contohnya, event login dari aplikasi mobile sempat tidak tercatat sampai
role `wisatawan` diberi `INSERT` dan `SELECT (id)` pada `activity_log` (Laravel menyimpan dengan
`INSERT ... RETURNING id`).

## Queue worker

Antrean (`QUEUE_CONNECTION=database`) hanya dipakai oleh job `RunPlaceDiscovery`, yaitu Discovery
tempat baru dari admin panel. Tanpa worker yang berjalan, Discovery tetap berstatus "queued".
Worker berjalan sebagai service systemd `smarttrips-queue` (User `smarttrips`, Group `www-data`,
UMask 0002, `queue:work --sleep=3 --tries=1 --timeout=900`, `Restart=always`). Jangan menjalankan
worker kedua secara manual. Cek dengan `systemctl status smarttrips-queue`; setelah kode job berubah
jalankan `php artisan queue:restart`, systemd akan menyalakannya lagi.

## Backup

Backup harian berjalan otomatis lewat `smarttrips-backup.timer` (pukul 02:30, `Persistent`) yang
menjalankan `/usr/local/sbin/smarttrips-backup` sebagai root:

- `pg_dump -F c` oleh role read-only `smarttrip_backup` ke `smarttrip_batam_<waktu>.dump`
- foto tempat (`storage/app/public`) ke `storage_<waktu>.tar.gz`
- disimpan di `/var/backups/smarttrips` (root, 700) selama 14 hari
- uji restore setiap kali backup: dump baru dipulihkan ke database sementara
  `smarttrip_restore_test`, jumlah baris `users`, `places`, `trips`, dan `activity_log` dicocokkan
  dengan database asli, arsip foto diperiksa dengan `tar -t`, lalu database sementara dihapus. Bila
  gagal, `smarttrips-backup.service` berstatus failed (`systemctl status smarttrips-backup`).

Backup ini masih berada di disk VM yang sama; belum ada salinan di host lain. Dump manual sebelum
perubahan besar tetap boleh dibuat di `/var/backups/`, contohnya
`smarttrip_batam-before-user3-cleanup-20261202-0911.dump`.

Update keamanan Debian dipasang otomatis oleh `unattended-upgrades` (`apt-daily-upgrade.timer`).

## Aplikasi mobile

Aplikasi mobile tidak ikut proses deploy di atas. Alamat API bawaan ada di
`smarttrip-mobile/lib/core/config/app_config.dart` (`https://smarttrips.my.id/api`) dan dapat
diganti saat build dengan `--dart-define=API_BASE_URL=...`.

Setiap push ke `master` yang mengubah `smarttrip-mobile/` menjalankan workflow
`.github/workflows/android-release.yml`: tes Flutter, build APK release, lalu GitHub Release baru
`android-<nomor>`. APK terbaru selalu ada di
https://github.com/OcatZ0/SmartTrip-PBLTRPL301/releases/latest/download/SmartTrip.apk. Workflow
juga dapat dijalankan manual dari tab Actions.

versionCode APK release memakai nomor run workflow, sehingga tiap release bisa dipasang menimpa
versi sebelumnya. APK yang di-build di laptop memakai versionCode 1, jadi tidak bisa dipasang
menimpa APK dari GitHub; hapus dulu aplikasinya bila perlu memasang build laptop.
