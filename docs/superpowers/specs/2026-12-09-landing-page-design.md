# Landing Page smarttrips.my.id

Tanggal: 9 Desember 2026. Status: disetujui di percakapan.

## Intent

`smarttrips.my.id` saat ini langsung mengalihkan ke login admin. Domain itu akan menjadi halaman
untuk **wisatawan**: menjelaskan apa yang dilakukan aplikasi SmartTrip, lalu membuat orang
mengunduh dan memasang APK Android. Admin panel tetap di `/admin`.

## Goals

- `/` menampilkan landing page; `/admin` tetap ke dashboard admin seperti sekarang.
- Isi, dari atas ke bawah:
  1. Header tetap: logo SmartTrip Batam dan tombol Unduh APK.
  2. Hero: foto Jembatan Barelang, judul dan subjudul tentang itinerary otomatis, tombol
     "Unduh untuk Android", keterangan gratis.
  3. Cara kerja dalam 3 langkah: pilih minat, simpan tempat dan atur budget, itinerary per hari
     beserta rute.
  4. Fitur: jam buka dan budget dihitung, rekomendasi hotel, peta live dengan tandai kunjungan,
     ganti tempat, bagikan trip, unduh PDF, ulasan.
  5. Screenshot aplikasi asli.
  6. Tempat ikonik: 6 kartu berfoto yang ditulis langsung di halaman (tanpa database): Masjid Agung
     Batam, Kamp Pengungsi Pulau Galang, Rumah Adat Limas Potong, Nongsa Point Marina, Harbour Bay
     Seafood, Mie Tarempa. Foto disalin sekali dari katalog produksi ke `public/images/landing/places/`.
  7. Cara memasang APK di luar Play Store: unduh, izinkan instal, buka.
  8. FAQ singkat dan footer (Politeknik Negeri Batam, PBL TRPL 301).
- Tombol unduh mengarah ke
  `https://github.com/OcatZ0/SmartTrip-PBLTRPL301/releases/latest/download/SmartTrip.apk`.

## Non-goals

- Link ke admin panel di landing page.
- Versi web untuk menyusun trip, login di web.
- Bahasa Inggris.

## Constraints

- Stack yang sudah ada: Blade dan Tailwind 4 lewat Vite, seperti halaman `/auth`.
- Halaman publik tanpa login dan tanpa akses database (keputusan pengguna).
- Sebagian foto katalog berasal dari pencarian Google Images; hak ciptanya tidak jelas (diterima pengguna).
- Bahasa Indonesia, tanpa em dash.

## Approaches

1. **Halaman Blade di backend Laravel yang ada (dipilih).** Ikut deploy yang sama, domain dan
   nginx yang sama, dan dapat membaca katalog untuk tempat populer.
2. Situs statis terpisah (GitHub Pages): domain sudah dipakai Laravel dan tidak dapat membaca
   katalog.
3. Framework frontend baru (React atau Vue): berlebihan untuk satu halaman yang hampir statis.

## Diputuskan

- Isi dan urutan bagian seperti di Goals (disetujui pengguna).
- Screenshot diambil dari build web Flutter di browser dengan ukuran layar HP (emulator Android
  belum terpasang; dipilih pengguna), terhubung ke backend lokal dengan clone database dan akun
  dummy; tidak memakai data atau akun produksi. Disimpan di `public/images/landing/`.

## Diserahkan ke pembangun

- Teks persis judul, subjudul, fitur, dan FAQ.
- Layar mana yang dijadikan screenshot (disarankan: katalog, itinerary, peta live, rekomendasi
  hotel).
- Detail visual, mengikuti warna aplikasi (primary #2B6FAB, navy #0A2440, kuning #F6B03C).
