# Landing Page smarttrips.my.id Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** `/` menampilkan landing page untuk wisatawan yang mengarahkan ke unduhan APK; `/admin` tetap ke admin panel.

**Architecture:** `Route::view('/', 'landing')` merender view Blade statis `landing.blade.php` (tanpa database) yang memakai Tailwind lewat entry Vite yang sudah ada. Screenshot aplikasi diambil dari build web Flutter yang terhubung ke backend lokal, disimpan sebagai gambar statis di `public/images/landing/`.

**Tech Stack:** Laravel 12, Blade, Tailwind 4 (`@vite(['resources/css/app.css', 'resources/js/app.js'])`), PHPUnit (SQLite in-memory), Flutter 3.47.2 web untuk screenshot.

**Spec:** `docs/superpowers/specs/2026-12-09-landing-page-design.md`

## Global Constraints

- Teks Bahasa Indonesia, tanpa em dash dan en dash.
- Tombol unduh: `https://github.com/OcatZ0/SmartTrip-PBLTRPL301/releases/latest/download/SmartTrip.apk`.
- Tidak ada link ke `/admin` di landing page.
- Warna: primary `#2B6FAB`, navy `#0A2440`, kuning `#F6B03C`.
- Logo: `public/images/logo.svg` dan `public/images/logo_white.png`; foto hero: `public/images/email-header.png`.
- Tanpa akses database di landing page.
- `/admin` tetap mengalihkan ke `/admin/dashboard`.

## Review Focus

- Foto tempat hilang atau gagal dimuat: kartu tetap menampilkan nama dan kecamatan (`alt` terisi), layout tidak rusak (Task 1).
- `/admin` tetap mengalihkan ke `/admin/dashboard` setelah `/` berubah (Task 1).
- Halaman di layar HP 360 px: tidak ada scroll horizontal. Kontainer memakai `max-w-*` dan `px-4`, galeri screenshot `overflow-x-auto` di dalam kontainernya sendiri (Task 3); tampilan di browser diperiksa pengguna.

---

### Task 1: Route, kerangka halaman, dan tempat ikonik

**Files:**
- Create: `smarttrip-api/resources/views/landing.blade.php`
- Create: `smarttrip-api/public/images/landing/places/{masjid-agung,kamp-galang,limas-potong,nongsa-marina,harbour-bay,mie-tarempa}.jpg` (disalin dari foto produksi places_id 3, 32, 51, 50, 58, 61; diperkecil ke lebar 800 px)
- Modify: `smarttrip-api/routes/web.php:13` (`Route::redirect('/', '/admin/login')` menjadi `Route::view('/', 'landing')->name('landing')`)
- Test: `smarttrip-api/tests/Feature/LandingPageTest.php`

**Interfaces:**
- Produces: route `GET /` bernama `landing`; view `landing` tanpa data dari controller; daftar tempat sebagai array PHP di awal view (`name`, `kecamatan`, `image`).

- [ ] **Step 1: Tulis tes yang gagal**
  - `test_the_home_page_is_the_landing_page`: `get('/')` → `assertOk()`, `assertSee('Unduh untuk Android')`, `assertSee('releases/latest/download/SmartTrip.apk', false)`, `assertDontSee('href="/admin', false)`.
  - `test_admin_still_starts_at_admin`: `get('/admin')` → `assertRedirect('/admin/dashboard')`.
  - `test_the_six_iconic_places_are_shown`: `assertSeeInOrder` keenam nama, dan `assertSee('images/landing/places/masjid-agung.jpg', false)`.
- [ ] **Step 2: Jalankan, pastikan gagal.** Run: `php artisan test --filter=LandingPageTest` → FAIL (`/` masih redirect).
- [ ] **Step 3: Implementasi** route dan view kerangka (header, hero dengan tombol unduh, bagian tempat ikonik); salin dan perkecil keenam foto.
- [ ] **Step 4: Jalankan tes** → PASS (3 tes).
- [ ] **Step 5: Commit** (format pesan proyek, tanpa baris co-author).

### Task 2: Screenshot aplikasi dari build web Flutter

**Files:**
- Create: `smarttrip-api/public/images/landing/katalog.png`, `itinerary.png`, `peta.png`, `hotel.png`

**Interfaces:**
- Produces: empat gambar portrait 390x844 (rasio HP), masing-masing di bawah 300 KB, nama file persis seperti di atas.

- [ ] **Step 1: Jalankan backend lokal** di `127.0.0.1:8077` terhadap clone `smarttrip_batam` dengan env override (`DB_HOST=127.0.0.1`, password role dari `pgpass.conf`, tanpa mencetaknya), seperti `serve.py` minggu 10.
  Expected: `GET http://127.0.0.1:8077/api/categories` → 200.
- [ ] **Step 2: Jalankan app web**: `flutter run -d web-server --web-port 8090 --dart-define=API_BASE_URL=http://127.0.0.1:8077/api` di `smarttrip-mobile`.
  Expected: `http://127.0.0.1:8090` terbuka. Bila request API diblok CORS, tambahkan header CORS hanya di backend lokal sementara (tidak di-commit).
- [ ] **Step 3: Login dengan akun dummy `tim_wisatawan`** (password dari berkas kredensial uji lokal) di browser bawaan dengan viewport 390x844, siapkan trip contoh dengan itinerary dan hotel.
- [ ] **Step 4: Ambil empat screenshot**: katalog (Beranda), itinerary satu hari, peta live, rekomendasi hotel. Pastikan tidak ada email asli, token, atau data pribadi di layar.
- [ ] **Step 5: Kompres** dengan Pillow ke PNG terkuantisasi di bawah 300 KB; periksa ukuran dengan `ls -la public/images/landing`.
- [ ] **Step 6: Matikan backend dan web server**, commit gambar.

### Task 3: Isi lengkap landing page

**Files:**
- Modify: `smarttrip-api/resources/views/landing.blade.php`
- Test: `smarttrip-api/tests/Feature/LandingPageTest.php`

**Interfaces:**
- Consumes: view dan daftar tempat dari Task 1; gambar dari Task 2 lewat `asset('images/landing/<nama>.png')`.

- [ ] **Step 1: Tulis tes yang gagal** `test_the_landing_page_has_every_section`: `get('/')` → `assertSeeInOrder(['Cara kerja', 'Fitur', 'Tempat ikonik', 'Cara memasang', 'Pertanyaan'])` dan `assertSee('images/landing/itinerary.png', false)`.
- [ ] **Step 2: Jalankan, pastikan gagal.** Run: `php artisan test --filter=test_the_landing_page_has_every_section`.
- [ ] **Step 3: Lengkapi view** sesuai urutan spec: header tetap, hero (foto Barelang, judul, subjudul, tombol, "Gratis"), cara kerja 3 langkah, fitur (7 butir dari spec), screenshot (4 gambar, scroll horizontal di HP, grid di desktop), tempat ikonik (kartu foto, nama, kecamatan), cara memasang APK (3 langkah), FAQ (gratis, iPhone belum tersedia, data lokasi hanya dipakai di HP untuk peta live), footer. Semua `<img>` punya `alt` dan `loading="lazy"` kecuali hero. `<title>` dan meta description berbahasa Indonesia.
- [ ] **Step 4: Jalankan tes** `php artisan test --filter=LandingPageTest` → PASS; lalu `npm run build` → sukses tanpa error.
- [ ] **Step 5: Jalankan seluruh tes** `php artisan test` → semua lulus; commit.
