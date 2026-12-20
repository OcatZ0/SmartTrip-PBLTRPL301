@php
    $apk = 'https://github.com/OcatZ0/SmartTrip-PBLTRPL301/releases/latest/download/SmartTrip.apk';

    $steps = [
        ['bi-heart-fill', 'Pilih minat', 'Pantai, sejarah, kuliner, atau belanja. Atur juga mana yang paling penting buatmu: jarak, budget, atau rating.'],
        ['bi-sliders', 'Simpan tempat dan atur trip', 'Simpan tempat yang wajib dikunjungi, lalu isi tanggal, jumlah hari, budget, dan hotel.'],
        ['bi-signpost-split-fill', 'Itinerary siap', 'SmartTrip menyusun urutan tempat per hari lengkap dengan jam, rute jalan, dan waktu makan siang.'],
    ];

    // [icon, icon colour, tile colour, title, body]
    $features = [
        ['bi-clock-history', '#2B6FAB', '#E6F0FA', 'Jam buka dan budget dihitung', 'Tempat hanya dijadwalkan saat buka, dan total biaya masuk tidak melewati budget.'],
        ['bi-building-fill', '#7C3AED', '#EDE9FE', 'Rekomendasi hotel', 'Hotel paling dekat dengan tujuanmu, paling hemat, dan rating terbaik ada di urutan teratas.'],
        ['bi-arrow-left-right', '#EA580C', '#FFEDD5', 'Ganti tempat', 'Kurang cocok dengan satu tempat? Tukar dengan pilihan lain yang tetap muat di jadwal.'],
        ['bi-people-fill', '#16A34A', '#DCFCE7', 'Bagikan trip', 'Ajak teman atau keluarga melihat itinerary lewat tautan undangan.'],
        ['bi-file-earmark-pdf-fill', '#E11D48', '#FFE4E6', 'Unduh PDF', 'Simpan itinerary sebagai PDF untuk dibuka tanpa internet.'],
        ['bi-star-fill', '#B45309', '#FEF3C7', 'Ulasan', 'Beri rating setelah berkunjung, dan baca ulasan wisatawan lain.'],
    ];

    $screens = [
        ['katalog', 'Katalog wisata dan kuliner'],
        ['itinerary', 'Itinerary per hari'],
        ['peta', 'Peta live dan rute'],
        ['hotel', 'Rekomendasi hotel'],
    ];

    $places = [
        ['Masjid Agung Batam', 'Batam Kota', 'masjid-agung', 'Religi'],
        ['Kamp Pengungsi Pulau Galang', 'Galang', 'kamp-galang', 'Sejarah'],
        ['Rumah Adat Limas Potong', 'Nongsa', 'limas-potong', 'Budaya'],
        ['Nongsa Point Marina', 'Nongsa', 'nongsa-marina', 'Pantai'],
        ['Harbour Bay Seafood', 'Batu Ampar', 'harbour-bay', 'Kuliner'],
        ['Mie Tarempa', 'Batam Kota', 'mie-tarempa', 'Kuliner'],
    ];

    $install = [
        ['bi-download', 'Unduh APK', 'Tekan tombol Unduh untuk Android dan buka file SmartTrip.apk setelah selesai diunduh.'],
        ['bi-shield-check', 'Izinkan pemasangan', 'Android akan bertanya karena aplikasi belum dari Play Store. Pilih Setelan, lalu aktifkan Izinkan dari sumber ini.'],
        ['bi-phone', 'Pasang dan buka', 'Tekan Pasang. Untuk memperbarui, cukup unduh APK terbaru dan pasang menimpa versi lama.'],
    ];

    $faq = [
        ['Apakah SmartTrip gratis?', 'Ya, gratis dan tanpa iklan.'],
        ['Apakah tersedia untuk iPhone?', 'Belum. Saat ini SmartTrip hanya tersedia untuk Android.'],
        ['Kenapa aplikasi meminta izin lokasi?', 'Lokasi hanya dipakai di HP untuk peta live dan menandai tempat yang sudah dikunjungi.'],
        ['Kenapa tidak ada di Play Store?', 'SmartTrip masih proyek kampus, jadi dibagikan langsung sebagai file APK.'],
    ];
@endphp
<!doctype html>
<html lang="id" class="scroll-smooth">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>SmartTrip Batam · Itinerary liburan Batam otomatis</title>
    <meta name="description" content="SmartTrip menyusun itinerary liburan di Batam per hari sesuai minat, jam buka, dan budget. Gratis untuk Android.">
    <link rel="icon" type="image/svg+xml" href="{{ asset('images/logo.svg') }}">
    <link rel="apple-touch-icon" href="{{ asset('images/logo.png') }}">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    @vite(['resources/css/app.css', 'resources/js/app.js'])
    <style>
        .landing-float { animation: landing-float 6s ease-in-out infinite; }
        .landing-float-late { animation: landing-float 6s ease-in-out -3s infinite; }
        @keyframes landing-float { 0%, 100% { transform: translateY(0); } 50% { transform: translateY(-12px); } }
        /* FAQ opens and closes smoothly; browsers without ::details-content just open it at once. */
        :root { interpolate-size: allow-keywords; }
        .landing-faq::details-content { block-size: 0; overflow: hidden; opacity: 0; transition: block-size .35s ease, opacity .35s ease, content-visibility .35s allow-discrete; }
        .landing-faq[open]::details-content { block-size: auto; opacity: 1; }
        @media (prefers-reduced-motion: reduce) {
            .landing-float, .landing-float-late { animation: none; }
            .landing-faq::details-content { transition: none; }
        }
    </style>
</head>
<body class="bg-[#F5F7FB] font-['Plus_Jakarta_Sans',ui-sans-serif,system-ui,sans-serif] text-[#14212F] antialiased">

<header class="fixed inset-x-0 top-0 z-30 border-b border-white/10 bg-[#0A2440]/80 backdrop-blur-md">
    <div class="mx-auto flex max-w-6xl items-center justify-between px-4 py-3">
        <a href="#" class="flex items-center gap-2 text-white">
            <img src="{{ asset('images/logo_white.png') }}" alt="" class="h-8 w-8">
            <span class="text-base font-extrabold">SmartTrip Batam</span>
        </a>
        <nav class="hidden items-center gap-6 text-sm font-semibold text-white/75 md:flex">
            <a href="#cara-kerja" class="hover:text-white">Cara kerja</a>
            <a href="#fitur" class="hover:text-white">Fitur</a>
            <a href="#tempat-ikonik" class="hover:text-white">Tempat</a>
            <a href="#pertanyaan" class="hover:text-white">Pertanyaan</a>
        </nav>
        <a href="{{ $apk }}" class="inline-flex items-center gap-2 rounded-[14px] bg-[#2B6FAB] px-4 py-2 text-sm font-bold text-white transition hover:opacity-90"><i class="bi bi-download" aria-hidden="true"></i>Unduh APK</a>
    </div>
</header>

<main>
    {{-- Hero: the Barelang dusk scene of the login pages, text on the left, the app on the right. --}}
    <section class="relative overflow-hidden bg-[#0A2440] pt-16 text-white">
        @include('auth.partials.barelang-scene')
        <div class="absolute inset-0 bg-gradient-to-r from-[#0A2440] via-[#0A2440]/70 to-transparent"></div>
        <div class="relative mx-auto grid max-w-6xl items-center gap-12 px-4 py-16 sm:py-24 lg:grid-cols-[1.1fr_0.9fr]">
            <div>
                <span class="inline-flex items-center gap-2 rounded-full bg-white/10 px-3 py-1 text-sm font-semibold text-[#F6B03C] ring-1 ring-white/15"><i class="bi bi-geo-alt-fill" aria-hidden="true"></i>Liburan di Batam</span>
                <h1 class="mt-5 text-4xl font-extrabold leading-tight sm:text-5xl lg:text-6xl">Itinerary liburanmu <span class="text-[#F6B03C]">disusun otomatis</span></h1>
                <p class="mt-5 max-w-xl text-lg text-white/80">Pilih minat, tanggal, dan budget. SmartTrip menyusun tempat yang dikunjungi setiap hari, lengkap dengan jam dan rutenya.</p>
                <div class="mt-8 flex flex-wrap items-center gap-4">
                    <a href="{{ $apk }}" class="inline-flex items-center gap-2 rounded-[14px] bg-[#2B6FAB] px-6 py-3.5 text-base font-bold text-white transition hover:opacity-90"><i class="bi bi-android2 text-xl" aria-hidden="true"></i>Unduh untuk Android</a>
                    <a href="#cara-kerja" class="inline-flex items-center gap-2 rounded-[14px] px-5 py-3.5 font-bold text-white/85 ring-1 ring-white/25 transition hover:bg-white/10"><i class="bi bi-play-circle" aria-hidden="true"></i>Lihat cara kerja</a>
                </div>
                <dl class="mt-10 grid max-w-md grid-cols-3 gap-4">
                    <div><dt class="text-xs text-white/60">Tempat</dt><dd class="text-2xl font-extrabold">100+</dd></div>
                    <div><dt class="text-xs text-white/60">Kategori</dt><dd class="text-2xl font-extrabold">10</dd></div>
                    <div><dt class="text-xs text-white/60">Biaya</dt><dd class="text-2xl font-extrabold text-[#F6B03C]">Gratis</dd></div>
                </dl>
            </div>
            <div class="relative mx-auto hidden h-[520px] w-full max-w-md sm:block">
                <img src="{{ asset('images/landing/katalog.png') }}" alt="" class="landing-float-late absolute left-0 top-12 w-52 rotate-[-6deg] rounded-[2rem] border-[6px] border-[#14212F] opacity-90 shadow-[0_18px_40px_-12px_rgba(10,36,64,0.35)]">
                <img src="{{ asset('images/landing/itinerary.png') }}" alt="Itinerary per hari di aplikasi SmartTrip" class="landing-float absolute right-0 top-0 w-60 rotate-[4deg] rounded-[2rem] border-[6px] border-[#14212F] shadow-[0_18px_40px_-12px_rgba(10,36,64,0.35)]">
                <div class="absolute bottom-6 left-6 flex items-center gap-3 rounded-[20px] bg-white px-4 py-3 text-[#14212F] shadow-[0_18px_40px_-12px_rgba(10,36,64,0.35)]">
                    <span class="flex h-10 w-10 items-center justify-center rounded-xl bg-[#E6F0FA] text-[#2B6FAB]"><i class="bi bi-magic text-lg" aria-hidden="true"></i></span>
                    <div><p class="text-sm font-bold">Itinerary siap</p><p class="text-xs text-[#5D6B7C]">2 hari, 12 tempat, sesuai budget</p></div>
                </div>
            </div>
        </div>
    </section>

    <section id="cara-kerja" class="mx-auto max-w-6xl scroll-mt-20 px-4 py-20">
        <p class="text-sm font-bold uppercase tracking-widest text-[#2B6FAB]">Mudah dipakai</p>
        <h2 class="mt-2 text-3xl font-extrabold sm:text-4xl">Cara kerja</h2>
        <ol class="relative mt-12 grid gap-8 md:grid-cols-3">
            <div class="absolute left-[16%] right-[16%] top-8 hidden h-0.5 bg-[#DBE2EC] md:block" aria-hidden="true"></div>
            @foreach ($steps as $i => [$icon, $title, $body])
                <li class="relative text-center">
                    <span class="relative mx-auto flex h-16 w-16 items-center justify-center rounded-[20px] bg-[#2B6FAB] text-2xl text-white">
                        <i class="bi {{ $icon }}" aria-hidden="true"></i>
                        <span class="absolute -right-2 -top-2 flex h-7 w-7 items-center justify-center rounded-full bg-[#F6B03C] text-xs font-extrabold text-[#0A2440] ring-4 ring-[#F5F7FB]">{{ $i + 1 }}</span>
                    </span>
                    <h3 class="mt-5 text-lg font-bold">{{ $title }}</h3>
                    <p class="mx-auto mt-2 max-w-xs text-[#5D6B7C]">{{ $body }}</p>
                </li>
            @endforeach
        </ol>
    </section>

    <section id="fitur" class="scroll-mt-20 bg-white py-20">
        <div class="mx-auto max-w-6xl px-4">
            <p class="text-sm font-bold uppercase tracking-widest text-[#2B6FAB]">Semua dalam satu aplikasi</p>
            <h2 class="mt-2 text-3xl font-extrabold sm:text-4xl">Fitur</h2>
            <div class="mt-12 grid gap-5 lg:grid-cols-3">
                {{-- The live map gets the big tile; the rest share the grid beside it. --}}
                <article class="relative overflow-hidden rounded-[20px] bg-[#0A2440] p-7 text-white lg:row-span-2">
                    <span class="flex h-12 w-12 items-center justify-center rounded-xl bg-white/15 text-xl"><i class="bi bi-map-fill" aria-hidden="true"></i></span>
                    <h3 class="mt-5 text-xl font-bold">Peta live</h3>
                    <p class="mt-2 text-white/80">Lihat rute hari ini di peta, ikuti urutan kunjungan, dan tandai tempat yang sudah dikunjungi.</p>
                    <img src="{{ asset('images/landing/peta.png') }}" alt="Peta live dengan rute hari ini" loading="lazy" class="mx-auto mt-8 -mb-24 w-56 rounded-[2rem] border-[6px] border-[#14212F] shadow-[0_18px_40px_-12px_rgba(10,36,64,0.35)]">
                </article>
                <div class="grid gap-5 sm:grid-cols-2 lg:col-span-2">
                    @foreach ($features as [$icon, $color, $tile, $title, $body])
                        <article class="group rounded-[20px] border border-[#DBE2EC] p-6 transition hover:border-transparent hover:shadow-[0_4px_16px_rgba(10,36,64,0.06)]">
                            <span class="flex h-12 w-12 items-center justify-center rounded-xl text-xl transition group-hover:scale-110" style="background: {{ $tile }}; color: {{ $color }}"><i class="bi {{ $icon }}" aria-hidden="true"></i></span>
                            <h3 class="mt-4 text-lg font-bold">{{ $title }}</h3>
                            <p class="mt-1.5 text-[#5D6B7C]">{{ $body }}</p>
                        </article>
                    @endforeach
                </div>
            </div>
        </div>
    </section>

    <section id="tampilan" class="scroll-mt-20 overflow-hidden bg-[#0A2440] py-20 text-white">
        <div class="mx-auto max-w-6xl px-4">
            <p class="text-sm font-bold uppercase tracking-widest text-[#F6B03C]">Lihat lebih dekat</p>
            <h2 class="mt-2 text-3xl font-extrabold sm:text-4xl">Tampilan aplikasi</h2>
            <div class="-mx-4 mt-12 flex snap-x gap-6 overflow-x-auto px-4 pb-6 lg:mx-0 lg:grid lg:grid-cols-4 lg:overflow-visible lg:px-0">
                @foreach ($screens as [$file, $caption])
                    <figure class="w-56 shrink-0 snap-start lg:w-auto {{ $loop->even ? 'lg:mt-10' : '' }}">
                        <img src="{{ asset("images/landing/{$file}.png") }}" alt="{{ $caption }}" loading="lazy" class="w-full rounded-[2rem] border-[6px] border-[#14212F] shadow-[0_18px_40px_-12px_rgba(10,36,64,0.35)] ring-1 ring-white/10">
                        <figcaption class="mt-4 text-center text-sm font-semibold text-white/80">{{ $caption }}</figcaption>
                    </figure>
                @endforeach
            </div>
        </div>
    </section>

    <section id="tempat-ikonik" class="mx-auto max-w-6xl scroll-mt-20 px-4 py-20">
        <p class="text-sm font-bold uppercase tracking-widest text-[#2B6FAB]">Inspirasi</p>
        <h2 class="mt-2 text-3xl font-extrabold sm:text-4xl">Tempat ikonik</h2>
        <p class="mt-2 text-[#5D6B7C]">Beberapa tempat yang bisa kamu masukkan ke itinerary.</p>
        <div class="mt-10 grid gap-5 sm:grid-cols-2 lg:grid-cols-3">
            @foreach ($places as [$name, $kecamatan, $image, $category])
                <article class="group relative h-64 overflow-hidden rounded-[20px] bg-[#DBE2EC] shadow-[0_4px_16px_rgba(10,36,64,0.06)]">
                    <img src="{{ asset("images/landing/places/{$image}.jpg") }}" alt="{{ $name }}" loading="lazy" class="absolute inset-0 h-full w-full object-cover transition duration-500 group-hover:scale-110">
                    <div class="absolute inset-0 bg-gradient-to-t from-[#0A2440]/90 via-[#0A2440]/20 to-transparent"></div>
                    <span class="absolute left-4 top-4 rounded-full bg-white/90 px-3 py-1 text-xs font-bold text-[#0A2440]">{{ $category }}</span>
                    <div class="absolute inset-x-0 bottom-0 p-5 text-white">
                        <h3 class="text-lg font-bold">{{ $name }}</h3>
                        <p class="mt-1 flex items-center gap-1 text-sm text-white/80"><i class="bi bi-geo-alt" aria-hidden="true"></i>{{ $kecamatan }}</p>
                    </div>
                </article>
            @endforeach
        </div>
    </section>

    <section id="cara-memasang" class="scroll-mt-20 bg-white py-20">
        <div class="mx-auto max-w-6xl px-4">
            <div class="overflow-hidden rounded-[20px] bg-[#2B6FAB] p-8 text-white sm:p-12">
                <p class="text-sm font-bold uppercase tracking-widest text-[#F6B03C]">Belum ada di Play Store</p>
                <h2 class="mt-2 text-3xl font-extrabold sm:text-4xl">Cara memasang di HP Android</h2>
                <ol class="mt-10 grid gap-6 md:grid-cols-3">
                    @foreach ($install as $i => [$icon, $title, $body])
                        <li class="rounded-[20px] bg-white/10 p-6 ring-1 ring-white/15 backdrop-blur">
                            <div class="flex items-center gap-3">
                                <span class="flex h-11 w-11 items-center justify-center rounded-xl bg-[#F6B03C] text-lg text-[#0A2440]"><i class="bi {{ $icon }}" aria-hidden="true"></i></span>
                                <span class="text-sm font-bold text-white/60">Langkah {{ $i + 1 }}</span>
                            </div>
                            <h3 class="mt-4 text-lg font-bold">{{ $title }}</h3>
                            <p class="mt-2 text-white/80">{{ $body }}</p>
                        </li>
                    @endforeach
                </ol>
                <a href="{{ $apk }}" class="mt-10 inline-flex items-center gap-2 rounded-[14px] bg-white px-6 py-3.5 font-bold text-[#2B6FAB] transition hover:opacity-90"><i class="bi bi-android2 text-xl" aria-hidden="true"></i>Unduh untuk Android</a>
            </div>
        </div>
    </section>

    <section id="pertanyaan" class="scroll-mt-20 py-20">
        <div class="mx-auto max-w-3xl px-4">
            <p class="text-center text-sm font-bold uppercase tracking-widest text-[#2B6FAB]">FAQ</p>
            <h2 class="mt-2 text-center text-3xl font-extrabold sm:text-4xl">Pertanyaan</h2>
            <div class="mt-10 space-y-3">
                @foreach ($faq as [$question, $answer])
                    <details class="landing-faq group rounded-[20px] bg-white p-5 shadow-[0_4px_16px_rgba(10,36,64,0.06)] ring-1 ring-[#DBE2EC] transition-shadow open:ring-[#2B6FAB]">
                        <summary class="flex cursor-pointer list-none items-center justify-between gap-4 font-bold [&::-webkit-details-marker]:hidden">
                            {{ $question }}
                            <span class="flex h-8 w-8 shrink-0 items-center justify-center rounded-full bg-[#E6F0FA] text-[#2B6FAB] transition duration-300 group-open:rotate-180 group-open:bg-[#2B6FAB] group-open:text-white"><i class="bi bi-chevron-down" aria-hidden="true"></i></span>
                        </summary>
                        <p class="mt-3 text-[#5D6B7C]">{{ $answer }}</p>
                    </details>
                @endforeach
            </div>
        </div>
    </section>
</main>

<footer class="bg-[#0A2440] py-10 text-sm text-white/70">
    <div class="mx-auto flex max-w-6xl flex-col gap-4 px-4 sm:flex-row sm:items-center sm:justify-between">
        <div class="flex items-center gap-2 text-white">
            <img src="{{ asset('images/logo_white.png') }}" alt="" class="h-7 w-7">
            <span class="font-extrabold">SmartTrip Batam</span>
        </div>
        <p>PBL TRPL 301, Politeknik Negeri Batam · © {{ date('Y') }}</p>
    </div>
</footer>

</body>
</html>
