// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get loginTitle => 'Selamat Datang Kembali';

  @override
  String get loginSubtitle => 'Masuk untuk lanjut merencanakan tripmu.';

  @override
  String get loginEmailLabel => 'Alamat Email';

  @override
  String get loginEmailHint => 'nama@email.com';

  @override
  String get loginPasswordLabel => 'Kata Sandi';

  @override
  String get loginPasswordHint => 'Minimal 8 karakter';

  @override
  String get loginShowPassword => 'Tampilkan kata sandi';

  @override
  String get loginHidePassword => 'Sembunyikan kata sandi';

  @override
  String get loginRememberMe => 'Ingat saya';

  @override
  String get loginForgotPassword => 'Lupa kata sandi?';

  @override
  String get loginSubmit => 'Masuk';

  @override
  String get loginOrSignInWith => 'atau';

  @override
  String get loginWithGoogle => 'Lanjut dengan Google';

  @override
  String get loginBrowseWithoutLogin => 'Lewati';

  @override
  String get loginNoAccount => 'Belum punya akun?';

  @override
  String get loginRegisterNow => 'Daftar sekarang';

  @override
  String get registerTitle => 'Buat Akun Baru';

  @override
  String get registerSubtitle =>
      'Daftar untuk mulai merencanakan tripmu di Batam.';

  @override
  String get registerNameLabel => 'Nama Lengkap';

  @override
  String get registerNameHint => 'cth. Dian Pratama';

  @override
  String get registerEmailLabel => 'Alamat Email';

  @override
  String get registerEmailHint => 'dian@example.com';

  @override
  String get registerPasswordLabel => 'Kata Sandi';

  @override
  String get registerPasswordHint => 'Minimal 8 karakter';

  @override
  String get registerPasswordRequirement => 'Minimal 8 karakter';

  @override
  String get registerPasswordStrength => 'Kekuatan Sandi';

  @override
  String get registerPasswordWeak => 'Lemah';

  @override
  String get registerPasswordMedium => 'Sedang';

  @override
  String get registerPasswordStrong => 'Kuat';

  @override
  String get registerPasswordVeryStrong => 'Sangat Kuat';

  @override
  String get registerConfirmPasswordLabel => 'Konfirmasi Kata Sandi';

  @override
  String get registerConfirmPasswordHint => 'Masukkan ulang kata sandi';

  @override
  String get registerTermsPrefix => 'Saya menyetujui ';

  @override
  String get registerTerms => 'Syarat & Ketentuan';

  @override
  String get registerTermsAnd => ' serta ';

  @override
  String get registerPrivacy => 'Kebijakan Privasi';

  @override
  String get registerTermsSuffix => ' SmartTrip.';

  @override
  String get registerSubmit => 'Daftar Akun';

  @override
  String get registerAlreadyHaveAccount => 'Sudah punya akun?';

  @override
  String get registerSignIn => 'Masuk';

  @override
  String get registerSuccessVerificationSent =>
      'Silakan cek email Anda untuk verifikasi akun.';

  @override
  String get validationNameRequired => 'Nama lengkap wajib diisi';

  @override
  String get validationEmailRequired => 'Email wajib diisi';

  @override
  String get validationEmailInvalid => 'Format email tidak valid';

  @override
  String get validationPasswordRequired => 'Kata sandi wajib diisi';

  @override
  String get validationPasswordMinLength => 'Kata sandi minimal 8 karakter';

  @override
  String get validationConfirmPasswordRequired =>
      'Konfirmasi kata sandi wajib diisi';

  @override
  String get validationConfirmPasswordMismatch =>
      'Konfirmasi kata sandi tidak cocok';

  @override
  String get validationTermsRequired =>
      'Anda harus menyetujui Syarat & Ketentuan';

  @override
  String get errorNetwork =>
      'Tidak dapat terhubung ke server. Periksa koneksi internetmu.';

  @override
  String get errorGeneric => 'Terjadi kesalahan. Coba lagi.';

  @override
  String get errorGoogleNotConfigured =>
      'Masuk dengan Google belum dikonfigurasi pada build ini.';

  @override
  String get actionRetry => 'Coba Lagi';

  @override
  String get actionBack => 'Kembali';

  @override
  String get actionCancel => 'Batal';

  @override
  String get actionSave => 'Simpan';

  @override
  String get catalogCreateTrip => 'Buat Trip';

  @override
  String get navHome => 'Home';

  @override
  String get navWishlist => 'Wishlist';

  @override
  String get navTrips => 'Trip Saya';

  @override
  String get navProfile => 'Profil';

  @override
  String get catalogLogin => 'Masuk';

  @override
  String get catalogEyebrow => 'PANDUAN WISATA BATAM';

  @override
  String get catalogGreeting => 'Halo, mau ke mana hari ini?';

  @override
  String get catalogSearchHint => 'Cari pantai, jembatan barelang, seafood...';

  @override
  String get catalogClearSearch => 'Hapus pencarian';

  @override
  String get catalogFilterAll => 'Semua';

  @override
  String get catalogFilterLodging => 'Hotel';

  @override
  String get catalogKecamatanAll => 'Semua kecamatan';

  @override
  String get catalogKecamatanPick => 'Pilih kecamatan';

  @override
  String catalogKecamatanCount(int count) {
    return '$count tempat';
  }

  @override
  String get catalogKecamatanLoadFailed => 'Daftar kecamatan gagal dimuat.';

  @override
  String catalogSectionKecamatan(String kecamatan) {
    return 'Destinasi di $kecamatan';
  }

  @override
  String catalogSectionInKecamatan(String title, String kecamatan) {
    return '$title di $kecamatan';
  }

  @override
  String get catalogSectionAll => 'Destinasi di Batam';

  @override
  String get catalogSectionTopRated => 'Rating tertinggi';

  @override
  String catalogSectionSearch(String query) {
    return 'Hasil untuk \"$query\"';
  }

  @override
  String catalogFavoriteCount(int count) {
    return '$count Favorit';
  }

  @override
  String get catalogNoReviews => 'Belum ada ulasan';

  @override
  String get catalogPriceFreeLabel => 'Tiket Masuk';

  @override
  String get catalogPriceFree => 'Gratis';

  @override
  String get catalogPriceFromLabel => 'Mulai dari';

  @override
  String get catalogPriceUnknownLabel => 'Harga';

  @override
  String get catalogPriceUnknown => 'Belum ada info';

  @override
  String get catalogTypeAttraction => 'Wisata';

  @override
  String get catalogTypeCulinary => 'Kuliner';

  @override
  String get catalogTypeLodging => 'Hotel';

  @override
  String get catalogSaveToWishlist => 'Simpan ke wishlist';

  @override
  String get catalogRemoveFromWishlist => 'Hapus dari wishlist';

  @override
  String get catalogWishlistFailed => 'Wishlist gagal diperbarui. Coba lagi.';

  @override
  String get catalogEmpty => 'Belum ada tempat di katalog.';

  @override
  String get catalogNoResults =>
      'Tidak ada tempat yang cocok. Coba kata kunci atau kategori lain.';

  @override
  String tripStepLabel(int step, int total, String name) {
    return 'Langkah $step dari $total: $name';
  }

  @override
  String get tripNameLabel => 'Nama Trip';

  @override
  String get tripNameHint => 'Biar mudah dikenali di Trip Tersimpan';

  @override
  String tripNameDefault(String dates) {
    return 'Trip Batam $dates';
  }

  @override
  String tripHoursPerDay(int hours) {
    return '$hours jam per hari';
  }

  @override
  String get tripScheduleLabel => 'Tanggal & durasi';

  @override
  String get tripScheduleHint => 'Ketuk tanggal mulai, lalu tanggal selesai.';

  @override
  String get tripDailyHoursLabel => 'Jam jalan-jalan per hari';

  @override
  String get tripDailyHoursHint => 'Pilih rekomendasi atau atur sendiri.';

  @override
  String get tripShortDayWarning =>
      'Kurang dari 4 jam: tiap hari hanya muat sedikit tempat.';

  @override
  String get tripStartDateShort => 'Mulai';

  @override
  String get tripEndDateShort => 'Selesai';

  @override
  String tripBudgetPerDay(String amount) {
    return '≈ Rp$amount per hari';
  }

  @override
  String get tripSetupHeader => 'Atur Trip';

  @override
  String tripDays(int count) {
    return '$count Hari';
  }

  @override
  String get tripDurationLongWarning =>
      'Lebih dari 7 hari boleh, tapi pilihan tempat di Batam bisa mulai terasa berulang.';

  @override
  String get tripBudgetLabel => 'Estimasi Anggaran per Orang';

  @override
  String get tripBudgetHint => 'Eksklusi tiket penerbangan utama';

  @override
  String get tripBudgetEconomy => 'Ekonomis';

  @override
  String get tripBudgetEconomyRange => '< 1 Jt';

  @override
  String get tripBudgetStandard => 'Standar';

  @override
  String get tripBudgetStandardRange => '1 - 2.5 Jt';

  @override
  String get tripBudgetPremium => 'Premium';

  @override
  String get tripBudgetPremiumRange => '> 2.5 Jt';

  @override
  String get validationBudgetRequired => 'Anggaran harus lebih dari 0';

  @override
  String get tripTimeZone => 'WIB';

  @override
  String get validationEndTimeAfterStart =>
      'Jam selesai harus setelah jam mulai';

  @override
  String get tripSetupNext => 'Lanjut ke wishlist';

  @override
  String get tripCancelTitle => 'Batalkan pembuatan trip?';

  @override
  String get tripCancelBody => 'Pengaturan yang belum disimpan akan hilang.';

  @override
  String get tripCancelStay => 'Lanjut Mengisi';

  @override
  String get tripCancelConfirm => 'Batalkan';

  @override
  String get tripWishlistSearchHint => 'Cari pantai, kuliner, museum...';

  @override
  String get tripWishlistNoResults => 'Tidak ada tempat yang cocok.';

  @override
  String get tripWishlistPin => 'Pin di peta';

  @override
  String tripWishlistRemove(String name) {
    return 'Hapus $name dari wishlist trip';
  }

  @override
  String get tripWishlistVisitLengthHint => 'Berapa lama kamu di tempat ini?';

  @override
  String get tripWishlistSave => 'Simpan';

  @override
  String get tripWishlistSummaryPlaces => 'Tempat';

  @override
  String get tripWishlistSummaryVisit => 'Total kunjungan';

  @override
  String tripWishlistHours(String hours) {
    return '±$hours jam';
  }

  @override
  String get tripWishlistActionFailed =>
      'Wishlist trip gagal diperbarui, coba lagi.';

  @override
  String get tripWishlistPicked => 'Terpilih';

  @override
  String get tripWishlistPageTitle => 'Tambahkan Tempat Favoritmu';

  @override
  String get tripWishlistPageSubtitle =>
      'Ketuk tempat yang wajib dikunjungi dalam liburan ini (opsional).';

  @override
  String get tripWishlistPins => 'Pin sendiri';

  @override
  String get tripWishlistHeader => 'Susun Wishlist';

  @override
  String get tripWishlistNext => 'Lanjut ke Minat & Prioritas (3/4)';

  @override
  String get tripPreferencesHeader => 'Pilih Minat dan Prioritas';

  @override
  String get tripPreferencesStepName => 'Preferensi & Prioritas';

  @override
  String get tripPreferencesTitle => 'Sesuaikan Karakter Trip-mu';

  @override
  String get tripPreferencesSubtitle =>
      'Algoritma cerdas kami akan mengoptimalkan rute sesuai bobot preferensimu.';

  @override
  String get tripInterestTitle => 'Minat untuk Trip Ini';

  @override
  String get tripInterestHint => 'Kategori yang diprioritaskan dalam trip ini:';

  @override
  String get validationInterestRequired => 'Pilih minimal 1 kategori';

  @override
  String get tripPriorityTitle => 'Apa yang Paling Penting Buatmu?';

  @override
  String get tripPriorityHint =>
      'Geser slider untuk mengatur prioritas komputasi rute.';

  @override
  String get tripPriorityInterest => 'Kesesuaian Minat Wisata';

  @override
  String get tripPriorityInterestMin => 'Eksplorasi Acak';

  @override
  String get tripPriorityInterestMax => 'Fokus Minat 100%';

  @override
  String get tripPriorityDistance => 'Jarak / Waktu Perjalanan';

  @override
  String get tripPriorityDistanceMin => 'Bebas Keliling';

  @override
  String get tripPriorityDistanceMax => 'Paling Cepat';

  @override
  String get tripPriorityBudget => 'Kepatuhan Anggaran';

  @override
  String get tripPriorityBudgetMin => 'Fleksibel Pengeluaran';

  @override
  String get tripPriorityBudgetMax => 'Ketat di Bawah Plafon';

  @override
  String get tripPriorityRating => 'Rating & Ulasan Terbaik';

  @override
  String get tripPriorityRatingMin => 'Spot Hidden Gem';

  @override
  String get tripPriorityRatingMax => 'Top Verified Only';

  @override
  String tripPriorityValue(int value, String level) {
    return '$value/10 ($level)';
  }

  @override
  String get tripPriorityLevelLow => 'Rendah';

  @override
  String get tripPriorityLevelMedium => 'Sedang';

  @override
  String get tripPriorityLevelHigh => 'Prioritas';

  @override
  String get tripPriorityLevelVeryHigh => 'Sangat Prioritas';

  @override
  String get tripSaveDefaultTitle =>
      'Simpan sebagai preferensi default profil saya';

  @override
  String get tripSaveDefaultHint =>
      'Diterapkan otomatis untuk perencanaan rute berikutnya';

  @override
  String get tripPreferencesNext => 'Lanjut ke Pilih Hotel (4/4)';

  @override
  String get tripHotelHeader => 'Pilih Hotel';

  @override
  String get tripHotelBadge => 'Penentu Titik Berangkat & Pulang';

  @override
  String get tripHotelTitle => 'Pilih Titik Menginap / Hotel';

  @override
  String get tripHotelSubtitle =>
      'Titik hotel menjadi acuan titik awal keberangkatan dan kepulangan harianmu agar rute keliling Batam seimbang.';

  @override
  String get tripHotelSearchHint => 'Cari nama hotel atau resort di Batam...';

  @override
  String get tripHotelTabRecommended => 'Rekomendasi Cerdas';

  @override
  String get tripHotelTabSearch => 'Cari Semua Hotel';

  @override
  String tripHotelRecommendedTitle(int count) {
    return '$count Hotel Rekomendasi';
  }

  @override
  String get tripHotelRecommendedBadge => 'Paling Cocok';

  @override
  String get tripHotelRecommendedHint =>
      'Disesuaikan dengan minat dan anggaran trip-mu';

  @override
  String tripHotelRank(int rank) {
    return 'Rekomendasi #$rank';
  }

  @override
  String get tripHotelSelect => 'Pilih Hotel Ini';

  @override
  String get tripHotelSelected => 'Hotel Dipilih';

  @override
  String get tripHotelNoRecommendation =>
      'Belum ada rekomendasi hotel. Cari hotel atau tambah manual.';

  @override
  String get tripHotelNoResult => 'Hotel tidak ditemukan.';

  @override
  String get tripHotelManual =>
      'Tidak menemukan hotelmu? Tambah hotel manual di peta';

  @override
  String get tripHotelInfoTitle => 'Optimalisasi Navigasi Harian';

  @override
  String get tripHotelInfoBody =>
      'Hotel yang kamu pilih menjadi titik awal dan akhir rute setiap hari.';

  @override
  String get tripHotelSelectedLabel => 'Titik Terpilih:';

  @override
  String get tripHotelNoneSelected => 'Belum dipilih';

  @override
  String get tripGenerateButton => 'Buat Itinerary Cerdas Sekarang';

  @override
  String get tripGenerateHint =>
      'SmartTrip akan menghitung rute, jam buka, dan durasi kunjungan.';

  @override
  String get mapPickerTitle => 'Pilih Lokasi di Peta';

  @override
  String get mapPickerHint => 'Ketuk peta untuk menaruh titik lokasi';

  @override
  String get mapPickerPinRequired =>
      'Ketuk peta untuk memilih lokasi terlebih dahulu';

  @override
  String get mapPickerNameLabel => 'Nama Tempat';

  @override
  String get mapPickerNameHint => 'cth. Hotel Harmoni';

  @override
  String get validationPlaceNameRequired => 'Nama tempat wajib diisi';

  @override
  String get generateTitle => 'Menyusun Perjalanan Terbaikmu';

  @override
  String get generateFailedTitle => 'Itinerary gagal dibuat';

  @override
  String get generateStepCandidates =>
      'Mengumpulkan tempat wishlist & rekomendasi';

  @override
  String get generateStepCandidatesHint => 'Mencocokkan minat dan anggaranmu';

  @override
  String get generateStepRoute => 'Menghitung estimasi rute antar tempat';

  @override
  String get generateStepRouteHint => 'Mengurutkan kunjungan dari hotel';

  @override
  String get generateStepSchedule => 'Menyesuaikan jadwal dengan jam buka';

  @override
  String get generateStepScheduleHint =>
      'Memastikan tiap hari muat di jam jalan-jalanmu';

  @override
  String get generateStage => 'TAHAP AKHIR KURASI';

  @override
  String get itineraryHeader => 'Trip Saya';

  @override
  String itineraryDayTab(int day, String date) {
    return 'Hari $day ($date)';
  }

  @override
  String get itineraryRecommended => 'Rekomendasi';

  @override
  String get itineraryFromWishlist => 'Dari Wishlist';

  @override
  String itineraryVisitMinutes(int minutes) {
    return '$minutes menit';
  }

  @override
  String itineraryDistance(String km) {
    return '± $km km dari tempat sebelumnya';
  }

  @override
  String get itineraryVisited => 'Sudah dikunjungi';

  @override
  String get itineraryOpenMap => 'Buka Rute Peta Live';

  @override
  String get itineraryEmpty => 'Itinerary belum dibuat untuk trip ini.';

  @override
  String get itineraryGenerateNow => 'Buat Itinerary';

  @override
  String get itineraryDayEmpty => 'Tidak ada tempat yang muat di hari ini.';

  @override
  String get itineraryOverpacked =>
      'Jadwal hari ini cukup padat, pertimbangkan mengganti satu tempat.';

  @override
  String get itineraryShortOfPlaces =>
      'Tempat yang cocok kurang untuk mengisi hari ini.';

  @override
  String itineraryDroppedWishlist(int count) {
    return '$count tempat wishlist tidak muat dan dilewati.';
  }

  @override
  String itineraryClosedWishlist(int count) {
    return '$count tempat wishlist tutup di semua hari trip dan dilewati.';
  }

  @override
  String itineraryStartFrom(String name) {
    return 'Berangkat dari $name';
  }

  @override
  String itineraryDayShort(int day) {
    return 'Hari $day';
  }

  @override
  String itineraryStopsCount(int count) {
    return '$count tempat';
  }

  @override
  String get itineraryUnknownPlace => 'Tempat tidak tersedia';

  @override
  String get liveMapTitle => 'Pelacakan Trip';

  @override
  String get liveMapStartDay => 'Mulai Hari Ini';

  @override
  String get liveMapTrackingActive => 'Tracking aktif';

  @override
  String get liveMapLocating => 'Mencari lokasi...';

  @override
  String get liveMapTrackingOff => 'Tracking belum aktif';

  @override
  String get liveMapCenter => 'Pusatkan lokasi';

  @override
  String get liveMapArrived => 'Kamu sudah tiba di lokasi tujuan!';

  @override
  String get liveMapAutoCheckIn => 'Auto Check-in ✓';

  @override
  String get liveMapMarkVisited => 'Selesai Dikunjungi';

  @override
  String get liveMapUnmarkVisited => 'Batalkan Tanda';

  @override
  String get liveMapNavigate => 'Buka Navigasi';

  @override
  String get liveMapStopsTitle => 'Rangkaian Kunjungan Hari Ini';

  @override
  String liveMapStopsCount(int count) {
    return '$count Destinasi';
  }

  @override
  String get liveMapStopVisited => 'Selesai';

  @override
  String get liveMapStopNext => 'Tujuan berikutnya';

  @override
  String get liveMapStopPending => 'Belum dikunjungi';

  @override
  String get liveMapNextBadge => 'Berikutnya';

  @override
  String liveMapAllocation(int minutes) {
    return 'Alokasi $minutes mnt';
  }

  @override
  String get liveMapHotel => 'Hotel';

  @override
  String get liveMapLongPressHint =>
      'Tekan lama penanda atau daftar tempat untuk menandai/membatalkan kunjungan.';

  @override
  String get liveMapPermissionDenied =>
      'Izin lokasi ditolak. Kamu tetap bisa menandai kunjungan secara manual.';

  @override
  String get liveMapLocationServiceOff =>
      'Layanan lokasi (GPS) mati. Nyalakan untuk pelacakan otomatis.';

  @override
  String get liveMapVisitQueued =>
      'Tidak ada koneksi. Tanda kunjungan disimpan dan dikirim otomatis nanti.';

  @override
  String get notificationChannelName => 'Kedatangan di Tempat Wisata';

  @override
  String get notificationChannelDescription =>
      'Pemberitahuan saat kamu tiba di tempat dalam itinerary hari ini.';

  @override
  String notificationArrivedTitle(String name) {
    return 'Kamu sudah tiba di $name';
  }

  @override
  String get notificationArrivedBody =>
      'Kunjunganmu otomatis ditandai. Selamat menikmati!';

  @override
  String get detailTitle => 'Detail Destinasi';

  @override
  String get detailFactVisit => 'Lama kunjungan';

  @override
  String get detailFactDistance => 'Jarak';

  @override
  String detailVisitMinutes(int minutes) {
    return '±$minutes menit';
  }

  @override
  String detailVisitHours(String hours) {
    return '±$hours jam';
  }

  @override
  String get detailAbout => 'Tentang';

  @override
  String get detailReadMore => 'Baca selengkapnya';

  @override
  String get detailReadLess => 'Tampilkan lebih sedikit';

  @override
  String get detailOpenMaps => 'Buka Maps';

  @override
  String get detailReviews => 'Ulasan';

  @override
  String get detailSeeAllReviews => 'Lihat semua';

  @override
  String get detailShowFewerReviews => 'Lebih sedikit';

  @override
  String detailReviewCount(String count) {
    return '$count ulasan';
  }

  @override
  String get detailNoReviews => 'Belum ada ulasan untuk tempat ini.';

  @override
  String get detailToday => 'Hari ini';

  @override
  String get detailYesterday => 'Kemarin';

  @override
  String detailDaysAgo(int days) {
    return '$days hari lalu';
  }

  @override
  String get detailAddToTrip => 'Tambah ke Trip';

  @override
  String get detailChooseTrip => 'Tambah ke trip mana?';

  @override
  String detailTripMeta(int days, String date) {
    return '$days hari · $date';
  }

  @override
  String get detailNoTrips =>
      'Kamu belum punya trip. Buat dulu, lalu tempat ini bisa ditambahkan.';

  @override
  String get detailTripFinished => 'Trip sudah selesai';

  @override
  String get detailTripHasItinerary => 'Itinerary sudah dibuat';

  @override
  String get detailNewTrip => 'Buat trip baru';

  @override
  String detailAddedToTrip(String title) {
    return 'Ditambahkan ke wishlist $title.';
  }

  @override
  String detailAlreadyInTrip(String title) {
    return 'Sudah ada di wishlist $title.';
  }

  @override
  String get detailLoadFailed => 'Detail tempat gagal dimuat.';

  @override
  String get detailFactHoursToday => 'Jam buka hari ini';

  @override
  String get detailHoursUnknown => 'Belum ada info';

  @override
  String get detailHoursClosedToday => 'Tutup hari ini';

  @override
  String get detailHoursClosed => 'Tutup';

  @override
  String get detailHoursAllDay => 'Buka 24 jam';

  @override
  String get detailOpenNow => 'Sedang buka';

  @override
  String get detailClosedNow => 'Sedang tutup';

  @override
  String get detailOpeningHours => 'Jam Operasional';

  @override
  String get detailEveryDay => 'Setiap hari';

  @override
  String get detailFactArea => 'Area';

  @override
  String get detailAreaOutdoor => 'Luar ruangan';

  @override
  String get detailAreaIndoor => 'Dalam ruangan';

  @override
  String get profileInterests => 'Minat kamu';

  @override
  String get profileInterestsHint => 'Dipilih otomatis setiap buat trip baru.';

  @override
  String get profilePriorities => 'Prioritas rute';

  @override
  String get profileWeightInterest => 'Sesuai minat';

  @override
  String get profileWeightInterestHint =>
      'Utamakan tempat dengan kategori pilihanmu';

  @override
  String get profileWeightDistance => 'Jarak & waktu tempuh';

  @override
  String get profileWeightDistanceHint => 'Utamakan tempat yang berdekatan';

  @override
  String get profileWeightBudget => 'Hemat biaya';

  @override
  String get profileWeightBudgetHint => 'Utamakan tempat murah atau gratis';

  @override
  String get profileWeightRating => 'Rating tempat';

  @override
  String get profileWeightRatingHint => 'Utamakan tempat dengan ulasan bagus';

  @override
  String get profileNeedInterest => 'Pilih minimal satu minat.';

  @override
  String get profileLoadFailed => 'Preferensi gagal dimuat.';

  @override
  String get profileChangePassword => 'Ganti kata sandi';

  @override
  String get profileLanguage => 'Bahasa';

  @override
  String get profileLanguageName => 'Indonesia';

  @override
  String get profileLogout => 'Keluar';

  @override
  String get profileLogoutTitle => 'Keluar dari akun?';

  @override
  String get profileLogoutBody =>
      'Kamu perlu masuk lagi untuk membuka trip-mu.';

  @override
  String get profilePasswordCurrent => 'Kata sandi saat ini';

  @override
  String get profilePasswordNew => 'Kata sandi baru';

  @override
  String get profilePasswordConfirm => 'Ulangi kata sandi baru';

  @override
  String get profilePasswordSubmit => 'Simpan kata sandi';

  @override
  String get profileEyebrow => 'PROFIL';

  @override
  String get profileHeadline => 'Atur trip sesuai gayamu';

  @override
  String get profilePasswordGoogleOnly =>
      'Akunmu dibuat lewat Google, jadi belum punya kata sandi. Buat kata sandi di sini supaya bisa masuk juga dengan email.';

  @override
  String get swapTitle => 'Ganti Tempat';

  @override
  String swapRainSubtitle(String name) {
    return 'Hari ini diprediksi hujan. Tempat dalam ruangan untuk mengganti $name ada di atas.';
  }

  @override
  String get swapTabRecommended => 'Rekomendasi';

  @override
  String get swapTabSearch => 'Cari Manual';

  @override
  String get swapSearchHint => 'Cari nama tempat';

  @override
  String get swapEmpty => 'Belum ada tempat pengganti yang cocok.';

  @override
  String get swapIndoor => 'Dalam ruangan';

  @override
  String get swapOutdoor => 'Luar ruangan';

  @override
  String get placeSheetTooltip => 'Detail tempat';

  @override
  String get placeSheetCustomPin => 'Pin yang kamu pasang sendiri di peta.';

  @override
  String get swapCurrentBadge => 'Tempat yang diganti';

  @override
  String swapDaySubtitle(int day) {
    return 'Jadwal Hari $day';
  }

  @override
  String get swapFilterNear => 'Dekat (< 3 km)';

  @override
  String get swapFilterRating => 'Rating 4.5+';

  @override
  String get swapFilterCheap => 'Hemat (≤ Rp50rb)';

  @override
  String get swapEngineTitle => 'Pengganti Cerdas';

  @override
  String get swapEngineBody =>
      'Diurutkan dari minat, jarak, anggaran dan rating trip-mu. Tempat yang tutup di hari ini tidak ikut.';

  @override
  String get swapBestTitle => 'Pilihan Alternatif Terbaik';

  @override
  String get swapSortedBy => 'Diurutkan: Paling Pas';

  @override
  String get swapSearchResults => 'Hasil Pencarian';

  @override
  String swapMatch(int percent) {
    return 'Cocok $percent%';
  }

  @override
  String get swapTopPick => 'Rekomendasi Utama';

  @override
  String get swapAlreadyInTrip => 'Sudah ada di trip ini';

  @override
  String swapRainNoIndoor(String name) {
    return 'Hari ini diprediksi hujan, tetapi belum ada tempat dalam ruangan yang cocok untuk mengganti $name.';
  }

  @override
  String get swapSummaryLabel => 'Ganti:';

  @override
  String get swapPickHint => 'Pilih tempat pengganti di atas';

  @override
  String get swapApply => 'Terapkan Penggantian';

  @override
  String get swapNoFilterResults =>
      'Tidak ada tempat yang cocok dengan filter ini.';

  @override
  String get stopSheetDetail => 'Detail Tempat Wisata';

  @override
  String get stopSheetDetailHint =>
      'Lihat deskripsi, fasilitas, tiket & ulasan';

  @override
  String get stopSheetSwap => 'Ganti Lokasi Wisata';

  @override
  String get stopSheetSwapHint =>
      'Cari alternatif tempat wisata lain untuk jadwal ini';

  @override
  String get stopSheetMaps => 'Buka di Google Maps';

  @override
  String get stopSheetMapsHint => 'Petunjuk arah navigasi rute ke lokasi';

  @override
  String stopSheetFromYou(String km) {
    return '± $km km dari lokasimu';
  }

  @override
  String swapSlot(int order) {
    return 'Tempat ke-$order hari ini';
  }

  @override
  String swapDriveMinutes(int minutes) {
    return '±$minutes mnt berkendara';
  }

  @override
  String swapRouteShorter(String km, int minutes) {
    return 'Rute hari ini lebih hemat ±$km km (±$minutes mnt).';
  }

  @override
  String swapRouteLonger(String km, int minutes) {
    return 'Rute hari ini bertambah ±$km km (±$minutes mnt).';
  }

  @override
  String get swapRouteSame =>
      'Searah dengan rute hari ini, jarak tempuh hampir sama.';

  @override
  String swapDeltaSave(String km) {
    return 'Hemat $km km';
  }

  @override
  String swapDeltaExtra(String km) {
    return '+$km km';
  }

  @override
  String get swapDeltaSame => '≈ sama';

  @override
  String swapDurationHours(int hours) {
    return '$hours jam';
  }

  @override
  String swapDurationHoursMinutes(int hours, int minutes) {
    return '${hours}j ${minutes}m';
  }

  @override
  String get swapBusyTitle => 'Mengganti tempat';

  @override
  String swapBusyMessage(String name, int day) {
    return '$name masuk ke jadwal Hari $day dan rutenya disusun ulang. Tunggu sebentar ya.';
  }

  @override
  String swapDone(String name) {
    return 'Diganti dengan $name.';
  }

  @override
  String get weatherClear => 'Cerah';

  @override
  String get weatherCloudy => 'Berawan';

  @override
  String get weatherFog => 'Berkabut';

  @override
  String get weatherRain => 'Hujan';

  @override
  String get weatherThunderstorm => 'Hujan petir';

  @override
  String weatherSummary(int min, int max, int chance) {
    return '$min-$max°C · peluang hujan $chance%';
  }

  @override
  String weatherRainWarning(int count) {
    return 'Diprediksi hujan, ada $count tempat luar ruangan hari ini. Pertimbangkan menggantinya dengan tempat dalam ruangan.';
  }

  @override
  String get weatherRainBadge => 'Hujan, ganti?';

  @override
  String weatherReminderTitle(String title) {
    return 'Cek cuaca untuk $title';
  }

  @override
  String get weatherReminderBody =>
      'Trip kamu tinggal 7 hari lagi. Prakiraan cuaca sudah bisa dilihat di itinerary.';

  @override
  String get weatherReminderChannel => 'Pengingat cuaca';

  @override
  String get weatherReminderChannelDescription =>
      'Pengingat cek prakiraan cuaca menjelang trip';

  @override
  String dayReminderTitle(String title, int day) {
    return '$title: hari ke-$day';
  }

  @override
  String dayReminderBody(int count, String first, String time) {
    return '$count tempat menunggu hari ini, mulai dari $first pukul $time.';
  }

  @override
  String get dayReminderChannel => 'Pengingat hari trip';

  @override
  String get dayReminderChannelDescription =>
      'Pengingat di awal setiap hari trip';

  @override
  String get tripPaceRelaxed => 'Santai';

  @override
  String get tripPaceStandard => 'Standar';

  @override
  String get tripPacePacked => 'Padat';

  @override
  String get tripSummaryBudget => 'Anggaran';

  @override
  String get tripSummaryDuration => 'Durasi';

  @override
  String get tripSummaryHours => 'Jam harian';

  @override
  String liveMapDay(int day) {
    return 'Hari $day';
  }

  @override
  String liveMapProgress(int visited, int total) {
    return '$visited dari $total tempat dikunjungi';
  }

  @override
  String get liveMapStop => 'Hentikan';

  @override
  String get liveMapDayDoneTitle => 'Perjalanan hari ini selesai!';

  @override
  String liveMapDayDoneBody(int total, int day) {
    return '$total tempat di Hari $day sudah kamu kunjungi.';
  }

  @override
  String liveMapDayDoneNext(int day) {
    return 'Lihat Hari $day';
  }

  @override
  String get liveMapDayDoneTrips => 'Kembali ke Trip Saya';

  @override
  String get dayPointPinOnMap => 'Pin di peta';

  @override
  String get dayPointPinOnMapHint =>
      'Untuk penginapan yang tidak ada di katalog';

  @override
  String get dayPointSearchTitle => 'Atau cari hotel';

  @override
  String get dayPointMainHotel => 'Hotel utama';

  @override
  String dayPointMainHotelCaption(String name) {
    return 'Sama seperti hari lainnya: $name';
  }

  @override
  String get dayPointSameAsStart => 'Sama dengan titik awal';

  @override
  String get dayPointSameAsStartCaption =>
      'Hari ini pulang ke tempat berangkat';

  @override
  String dayPointStartTitle(int day) {
    return 'Titik awal Hari $day';
  }

  @override
  String dayPointEndTitle(int day) {
    return 'Titik akhir Hari $day';
  }

  @override
  String get dayPointStart => 'Mulai';

  @override
  String get dayPointEnd => 'Selesai';

  @override
  String get dayPointChange => 'Ganti';

  @override
  String dayPointEndAt(String name) {
    return 'Selesai di $name';
  }

  @override
  String get dayPointBusyTitle => 'Menghitung ulang rute';

  @override
  String dayPointBusyStart(int day) {
    return 'Menyimpan titik awal Hari $day dan menyusun ulang rutenya. Tunggu sebentar ya.';
  }

  @override
  String dayPointBusyEnd(int day) {
    return 'Menyimpan titik akhir Hari $day dan menyusun ulang rutenya. Tunggu sebentar ya.';
  }

  @override
  String get tripHotelBusyTitle => 'Menyimpan titik perjalanan';

  @override
  String get tripHotelBusySimple =>
      'Hotel disimpan sebagai titik awal dan akhir setiap hari. Tunggu sebentar ya.';

  @override
  String get tripHotelBusyDetail =>
      'Hotel dan titik awal/akhir tiap hari disimpan, rute tiap hari ikut disiapkan. Tunggu sebentar ya.';

  @override
  String dayPointSaved(int day) {
    return 'Titik Hari $day disimpan, rutenya dihitung ulang.';
  }

  @override
  String get tripHotelModeSimple => 'Simpel';

  @override
  String get tripHotelModeDetail => 'Detail';

  @override
  String get tripHotelModeSimpleHint =>
      'Satu hotel untuk semua hari: berangkat dan pulang ke hotel yang sama.';

  @override
  String get tripHotelModeDetailHint =>
      'Pindah hotel di tengah trip? Atur titik mulai dan selesai tiap hari di bawah.';

  @override
  String get tripHotelMainLabel => 'Hotel utama';

  @override
  String get tripHotelPerDayTitle => 'Titik mulai & selesai per hari';

  @override
  String get tripHotelPerDayHint =>
      'Defaultnya hotel utama. Ganti hari yang berbeda saja.';

  @override
  String get tripHotelPickMainFirst => 'Pilih hotel utama dulu';

  @override
  String get wishlistEyebrow => 'KOLEKSIMU';

  @override
  String get wishlistTitle => 'Wishlist Saya';

  @override
  String get wishlistSearchHint => 'Cari di wishlist';

  @override
  String wishlistSavedCount(int count) {
    return '$count tempat tersimpan';
  }

  @override
  String get wishlistSortTitle => 'Urutkan';

  @override
  String get wishlistSortNewest => 'Baru disimpan';

  @override
  String get wishlistSortRating => 'Rating tertinggi';

  @override
  String get wishlistSortName => 'Nama (A-Z)';

  @override
  String get wishlistSortCost => 'Biaya terendah';

  @override
  String get wishlistSelect => 'Pilih banyak';

  @override
  String get wishlistSelectDone => 'Selesai';

  @override
  String wishlistSelectedCount(int count) {
    return '$count dipilih';
  }

  @override
  String get wishlistSelectHint =>
      'Pilih tempat untuk dihapus atau dimasukkan ke trip';

  @override
  String get wishlistRemove => 'Hapus';

  @override
  String wishlistRemoved(String name) {
    return '$name dihapus dari wishlist.';
  }

  @override
  String get wishlistUndo => 'Batalkan';

  @override
  String wishlistRemovedMany(int count) {
    return '$count tempat dihapus dari wishlist.';
  }

  @override
  String wishlistRemoveFailed(int count) {
    return '$count tempat gagal dihapus. Coba lagi.';
  }

  @override
  String wishlistAddedMany(int count, String title) {
    return '$count tempat ditambahkan ke wishlist $title.';
  }

  @override
  String wishlistAddFailed(int count) {
    return '$count tempat gagal ditambahkan.';
  }

  @override
  String get wishlistGuestTitle => 'Masuk untuk melihat wishlist';

  @override
  String get wishlistGuestBody =>
      'Tempat yang kamu simpan dengan ikon hati akan terkumpul di sini.';

  @override
  String get wishlistEmptyTitle => 'Wishlist masih kosong';

  @override
  String get wishlistEmptyBody =>
      'Tekan ikon hati pada tempat di katalog untuk menyimpannya ke sini.';

  @override
  String get wishlistExplore => 'Jelajahi katalog';

  @override
  String get wishlistClearFilters => 'Hapus filter';

  @override
  String get wishlistLoadFailed => 'Wishlist gagal dimuat. Coba lagi.';

  @override
  String get forgotTitle => 'Lupa Kata Sandi';

  @override
  String get forgotSubtitle =>
      'Masukkan email akunmu. Kami kirim tautan untuk membuat kata sandi baru.';

  @override
  String get forgotSubmit => 'Kirim Tautan';

  @override
  String get forgotSentTitle => 'Cek email kamu';

  @override
  String get forgotSentFallback =>
      'Jika email terdaftar, tautan atur ulang kata sandi telah dikirim.';

  @override
  String get forgotSentHint =>
      'Buka tautan di email itu, buat kata sandi baru, lalu kembali ke sini untuk masuk. Tautan berlaku 60 menit.';

  @override
  String get forgotRemembered => 'Ingat kata sandimu?';

  @override
  String get onboardingTitle => 'Pilih minat wisatamu';

  @override
  String onboardingGreeting(String name) {
    return 'Hai $name, apa yang kamu suka?';
  }

  @override
  String get onboardingSubtitle =>
      'Pilih minimal satu minat. Rekomendasi tempat dan itinerary akan menyesuaikan pilihanmu.';

  @override
  String get onboardingPickHint => 'Pilih minimal satu minat untuk lanjut';

  @override
  String onboardingSelectedCount(int count) {
    return '$count minat dipilih. Bisa diubah kapan saja di Profil.';
  }

  @override
  String get onboardingContinue => 'Selesai & Mulai Jelajahi';

  @override
  String onboardingStep(int step) {
    return 'LANGKAH $step DARI 2';
  }

  @override
  String get onboardingNext => 'Lanjut';

  @override
  String get onboardingBack => 'Kembali';

  @override
  String get onboardingPriorityTitle => 'Atur prioritasmu';

  @override
  String get onboardingPrioritySubtitle =>
      'Geser 0 (tidak penting) sampai 10 (paling penting). Sistem memakai nilai ini untuk menghitung rekomendasi tempat dan rute itinerary-mu.';

  @override
  String get onboardingPriorityHint =>
      'Nilai awal 5 berarti semua faktor sama penting. Bisa diubah kapan saja di Profil.';

  @override
  String get detailWishlistSaved => 'Tersimpan di wishlist';

  @override
  String get detailWishlistRemoved => 'Dihapus dari wishlist';

  @override
  String get detailWishlistView => 'Lihat';

  @override
  String get savedTripsEyebrow => 'PERJALANANMU';

  @override
  String get savedTripsTitle => 'Trip Tersimpan';

  @override
  String get savedTripsShared => 'Dibagikan';

  @override
  String savedTripsEmptyTitle(String status) {
    return 'Belum ada trip $status';
  }

  @override
  String get savedTripsEmptyBody => 'Trip pertamamu tinggal 1 tap lagi!';

  @override
  String get savedTripsEmptyOtherBody =>
      'Trip dengan status ini akan tampil di sini.';

  @override
  String savedTripsTabSemantics(String label, int count) {
    return '$label, $count trip';
  }

  @override
  String get tripStatusOngoing => 'Berlangsung';

  @override
  String get tripStatusUpcoming => 'Akan Datang';

  @override
  String get tripStatusDone => 'Selesai';

  @override
  String get tripStatusDraft => 'Draft';

  @override
  String get tripMenuManage => 'Kelola trip';

  @override
  String get tripMenuExport => 'Ekspor PDF';

  @override
  String get tripMenuInvite => 'Undang ke Itinerary';

  @override
  String get tripMenuEdit => 'Ubah Trip';

  @override
  String get tripMenuRegenerate => 'Buat Ulang Itinerary';

  @override
  String get tripMenuDelete => 'Hapus Trip';

  @override
  String tripCardDayOf(int day, int total) {
    return 'Hari $day/$total';
  }

  @override
  String get tripCardUnscheduled => 'Belum dijadwalkan';

  @override
  String tripCardDays(int count) {
    return '$count hari';
  }

  @override
  String get tripCardLive => 'Sedang berjalan';

  @override
  String tripCardWishlistCount(int count) {
    return '$count di wishlist';
  }

  @override
  String tripCardPlaces(int count) {
    return '$count tempat';
  }

  @override
  String get tripCardNoDates => 'Tanggal belum diatur';

  @override
  String get tripCardProgress => 'Progres kunjungan';

  @override
  String tripCardVisited(int visited, int total) {
    return '$visited/$total tempat';
  }

  @override
  String get tripCardSpent => 'Terpakai';

  @override
  String get tripCardBudget => 'Anggaran';

  @override
  String get tripCardOpenLiveMap => 'Lihat Live Map';

  @override
  String get tripCardSeeDetail => 'Lihat detail';

  @override
  String get tripCardReview => 'Beri ulasan';

  @override
  String get tripCardNextStep => 'Langkah berikutnya';

  @override
  String get tripCardSetPreferences => 'Atur preferensi';

  @override
  String get tripCardContinue => 'Lanjutkan';

  @override
  String get sharedTripsLinkRequired =>
      'Tempel tautan undangan dari pemilik trip.';

  @override
  String get sharedTripsLinkInvalid =>
      'Tautan undangan tidak valid atau sudah dimatikan pemilik trip.';

  @override
  String get sharedTripsEmpty => 'Belum ada trip yang dibagikan kepadamu.';

  @override
  String get sharedTripsHaveLink => 'Punya tautan undangan?';

  @override
  String get sharedTripsLinkHint => 'Tempel tautan di sini';

  @override
  String get sharedTripsJoin => 'Gabung';

  @override
  String sharedTripsFrom(String owner) {
    return 'Dari $owner';
  }

  @override
  String get sharedTripsNoItinerary => 'Itinerary belum dibuat';

  @override
  String get inviteTitle => 'Undang ke Itinerary';

  @override
  String get inviteSubtitle =>
      'Viewer hanya dapat melihat trip ini, tidak dapat mengubahnya.';

  @override
  String get inviteEmailHint => 'Email pengguna SmartTrip';

  @override
  String get inviteEmailInvalid => 'Masukkan email yang valid.';

  @override
  String get inviteSend => 'Kirim Undangan';

  @override
  String inviteSent(String email) {
    return 'Undangan dikirim ke $email jika terdaftar di SmartTrip. Ia menjadi viewer setelah membuka tautannya.';
  }

  @override
  String get inviteLinkTitle => 'Tautan undangan';

  @override
  String get inviteLinkHint =>
      'Penerima perlu login, lalu otomatis menjadi viewer.';

  @override
  String get inviteLinkCreate => 'Buat tautan undangan';

  @override
  String get inviteLinkDisable => 'Matikan tautan';

  @override
  String get inviteLinkDisabled =>
      'Tautan undangan dimatikan. Viewer yang sudah bergabung tetap punya akses.';

  @override
  String get inviteLinkCopy => 'Salin tautan';

  @override
  String get inviteLinkCopied => 'Tautan undangan disalin';

  @override
  String get inviteViewersTitle => 'Yang dapat melihat';

  @override
  String get inviteViewersEmpty => 'Belum ada viewer.';

  @override
  String get inviteRevoke => 'Cabut akses';

  @override
  String inviteRevokeTitle(String name) {
    return 'Cabut akses $name?';
  }

  @override
  String inviteRevokeBody(String name) {
    return '$name tidak bisa lagi melihat itinerary ini. Kamu bisa mengundangnya lagi kapan saja.';
  }

  @override
  String get inviteRevokeConfirm => 'Cabut Akses';

  @override
  String get reviewRating5 => 'Luar biasa';

  @override
  String get reviewRating4 => 'Sangat puas';

  @override
  String get reviewRating3 => 'Cukup baik';

  @override
  String get reviewRating2 => 'Kurang puas';

  @override
  String get reviewRating1 => 'Mengecewakan';

  @override
  String get reviewRatingPick => 'Pilih 1 sampai 5 bintang';

  @override
  String get reviewRatingRequired => 'Pilih rating 1 sampai 5 bintang.';

  @override
  String get reviewSent => 'Ulasan terkirim. Terima kasih!';

  @override
  String get reviewUpdated => 'Ulasan diperbarui.';

  @override
  String get reviewDeleteTitle => 'Hapus ulasan?';

  @override
  String get reviewDeleteBody =>
      'Ulasanmu untuk tempat ini akan dihapus dan rating tempat ikut diperbarui.';

  @override
  String get reviewDeleted => 'Ulasan dihapus.';

  @override
  String get actionDelete => 'Hapus';

  @override
  String get reviewWrite => 'Beri Ulasan';

  @override
  String get reviewEdit => 'Ubah Ulasan';

  @override
  String get reviewEditOwn => 'Ubah Ulasanmu';

  @override
  String get reviewQuestion => 'Bagaimana pengalamanmu?';

  @override
  String reviewStars(int count) {
    return '$count bintang';
  }

  @override
  String get reviewComment => 'Komentar ';

  @override
  String get reviewOptional => '(opsional)';

  @override
  String get reviewCommentHint =>
      'Ceritakan pengalaman atau tips untuk wisatawan lain';

  @override
  String get reviewSubmit => 'Kirim Ulasan';

  @override
  String get actionSaveChanges => 'Simpan Perubahan';

  @override
  String get reviewStopHint => 'Nilai tempat ini setelah berkunjung';

  @override
  String get pdfPreparing => 'Menyiapkan PDF: peta, foto, dan cuaca...';

  @override
  String get pdfFailed => 'Gagal mengekspor PDF. Coba lagi.';

  @override
  String get regenerateTitle => 'Buat ulang itinerary?';

  @override
  String get regenerateBody =>
      'Ubah tempat wajib di wishlist, lalu lanjutkan langkahnya sampai Buat Itinerary. Itinerary sekarang tetap ada sampai yang baru selesai dibuat, lalu diganti bersama tanda sudah dikunjungi.';

  @override
  String get actionContinue => 'Lanjut';

  @override
  String get itinerarySharedNotice =>
      'Trip ini dibagikan kepadamu. Kamu hanya dapat melihatnya.';

  @override
  String get tripEditResetTitle => 'Itinerary akan dibuat ulang';

  @override
  String get tripEditResetBody =>
      'Mengubah jumlah hari, anggaran, tanggal mulai, atau jam harian menghapus itinerary yang sekarang. Setelah disimpan, buat itinerary lagi dari halaman trip.';

  @override
  String get tripEditSaved => 'Perubahan trip disimpan';

  @override
  String get joinInvalid =>
      'Tautan undangan tidak valid atau sudah dimatikan pemilik trip.';

  @override
  String get joinOpening => 'Membuka undangan trip...';

  @override
  String get joinToTrips => 'Ke Trip Tersimpan';

  @override
  String get tripDeleteTitle => 'Hapus trip?';

  @override
  String tripDeleteBody(String title) {
    return '\"$title\" beserta itinerary-nya akan hilang dari daftar trip. Viewer juga tidak dapat membukanya lagi.';
  }

  @override
  String tripDeleted(String title) {
    return 'Trip \"$title\" dihapus';
  }

  @override
  String get tripUntitled => 'Trip tanpa judul';

  @override
  String get registerTermsBody => 'Syarat & Ketentuan SmartTrip.';

  @override
  String get registerPrivacyBody => 'Kebijakan Privasi SmartTrip.';

  @override
  String pdfPage(int page, int total) {
    return 'Halaman $page dari $total';
  }

  @override
  String pdfDailyHours(String start, String end) {
    return 'jam harian $start - $end';
  }

  @override
  String pdfStartPoint(String name) {
    return 'Titik awal: $name';
  }

  @override
  String get pdfStatDays => 'hari';

  @override
  String get pdfStatPlaces => 'tempat';

  @override
  String get pdfStatDistance => 'jarak tempuh';

  @override
  String get pdfStatTravel => 'di perjalanan';

  @override
  String get pdfRouteMap => 'Peta perjalanan';

  @override
  String get pdfStartLegend => 'A = titik awal';

  @override
  String get pdfForecast => 'Prakiraan cuaca';

  @override
  String pdfBudgetEstimate(String cost, String budget) {
    return 'Estimasi biaya tempat $cost dari anggaran $budget';
  }

  @override
  String pdfBudgetOver(String amount) {
    return 'Lebih $amount';
  }

  @override
  String pdfBudgetLeft(String amount) {
    return 'Sisa $amount';
  }

  @override
  String get pdfBudgetNote =>
      'Tiket dan biaya masuk tempat saja; penginapan, makan di luar daftar, dan transportasi belum termasuk.';

  @override
  String get pdfGroupType => 'Jenis tempat';

  @override
  String get pdfGroupSource => 'Asal pilihan';

  @override
  String get pdfYourPick => 'Pilihanmu';

  @override
  String get pdfGroupSetting => 'Suasana';

  @override
  String pdfRainChance(int chance) {
    return 'Hujan $chance%';
  }

  @override
  String get pdfDayEmpty =>
      'Belum ada tempat pada hari ini. Buat atau lengkapi itinerary di aplikasi.';

  @override
  String get pdfEndPin => 'S';

  @override
  String pdfDayLegend(String dot) {
    return 'A = titik awal $dot S = titik selesai $dot angka = urutan kunjungan';
  }

  @override
  String pdfDayLegendLoop(String dot) {
    return 'A = titik awal dan selesai $dot angka = urutan kunjungan';
  }

  @override
  String get pdfFactDistance => 'Jarak';

  @override
  String get pdfFactTravel => 'Di perjalanan';

  @override
  String get pdfFactAtPlaces => 'Di tempat';

  @override
  String get pdfFactCost => 'Biaya tempat';

  @override
  String get pdfFactEnds => 'Selesai sekitar';

  @override
  String pdfDepartFrom(String name) {
    return 'Berangkat dari $name';
  }

  @override
  String get pdfLunchBreak =>
      'Istirahat makan siang 1 jam, tempat bebas dipilih';

  @override
  String pdfArriveAt(String name) {
    return 'Tiba di $name';
  }

  @override
  String pdfRainWarning(int chance, int count) {
    return 'Prakiraan hujan $chance% dan ada $count tempat outdoor. Siapkan payung, atau tukar tempat outdoor dengan tempat indoor lewat aplikasi.';
  }

  @override
  String pdfOverrunWarning(String time, String end) {
    return 'Jadwal diperkirakan selesai $time, melewati jam selesai harian $end.';
  }

  @override
  String get pdfDashedWarning =>
      'Sebagian rute digambar garis putus-putus karena rute jalannya belum ada; jarak dan waktunya perkiraan.';

  @override
  String get pdfLunch => 'Makan siang';

  @override
  String get pdfFree => 'Gratis';

  @override
  String pdfCostGuess(String cost) {
    return 'perkiraan $cost';
  }

  @override
  String pdfMinutesHere(int minutes) {
    return '$minutes mnt di sini';
  }

  @override
  String pdfUntil(String time) {
    return 's/d $time';
  }

  @override
  String pdfFromPrevious(String distance, String dot, String duration) {
    return '$distance km $dot $duration dari titik sebelumnya';
  }

  @override
  String get pdfScanForRoute => 'Pindai untuk rute';

  @override
  String get pdfPracticalInfo => 'Info praktis';

  @override
  String get pdfEmergency => 'Nomor darurat';

  @override
  String get pdfEmergencyAll => 'Panggilan darurat (semua layanan)';

  @override
  String get pdfPolice => 'Polisi';

  @override
  String get pdfAmbulance => 'Ambulans';

  @override
  String get pdfFireBrigade => 'Pemadam kebakaran';

  @override
  String get pdfPacking => 'Bawaan';

  @override
  String get pdfNotes => 'Catatan';

  @override
  String pdfFooterNote(String date) {
    return 'Jam dan jarak adalah perkiraan dari rute di aplikasi dengan kecepatan rata-rata 27,5 km/jam, bukan kondisi lalu lintas saat itu. Pindai QR di setiap tempat untuk membuka navigasi Google Maps. Dibuat $date dengan SmartTrip Batam.';
  }

  @override
  String get pdfPackId => 'KTP atau identitas lain';

  @override
  String get pdfPackPhone => 'Ponsel, charger, dan power bank';

  @override
  String get pdfPackCash => 'Uang tunai untuk tiket, parkir, dan jajanan';

  @override
  String get pdfPackUmbrella => 'Payung atau jas hujan';

  @override
  String get pdfPackSun => 'Tabir surya, topi, dan air minum';

  @override
  String get pdfPackBeach => 'Baju ganti dan sandal untuk pantai';

  @override
  String get pdfPackMedicine => 'Obat-obatan pribadi';

  @override
  String get pdfWeatherPartlyCloudy => 'Cerah berawan';

  @override
  String get pdfWeatherDrizzle => 'Gerimis';

  @override
  String get pdfWeatherShowers => 'Hujan lokal';

  @override
  String pdfMinutes(int minutes) {
    return '$minutes mnt';
  }

  @override
  String pdfHours(int hours) {
    return '$hours jam';
  }

  @override
  String pdfHoursMinutes(int hours, int minutes) {
    return '$hours j $minutes mnt';
  }

  @override
  String get pdfMapOffline => 'Peta latar tidak tersedia (offline)';
}
