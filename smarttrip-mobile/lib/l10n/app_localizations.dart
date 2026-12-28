import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  /// No description provided for @loginTitle.
  ///
  /// In id, this message translates to:
  /// **'Selamat Datang Kembali'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Masuk untuk lanjut merencanakan tripmu.'**
  String get loginSubtitle;

  /// No description provided for @loginEmailLabel.
  ///
  /// In id, this message translates to:
  /// **'Alamat Email'**
  String get loginEmailLabel;

  /// No description provided for @loginEmailHint.
  ///
  /// In id, this message translates to:
  /// **'nama@email.com'**
  String get loginEmailHint;

  /// No description provided for @loginPasswordLabel.
  ///
  /// In id, this message translates to:
  /// **'Kata Sandi'**
  String get loginPasswordLabel;

  /// No description provided for @loginPasswordHint.
  ///
  /// In id, this message translates to:
  /// **'Minimal 8 karakter'**
  String get loginPasswordHint;

  /// No description provided for @loginShowPassword.
  ///
  /// In id, this message translates to:
  /// **'Tampilkan kata sandi'**
  String get loginShowPassword;

  /// No description provided for @loginHidePassword.
  ///
  /// In id, this message translates to:
  /// **'Sembunyikan kata sandi'**
  String get loginHidePassword;

  /// No description provided for @loginRememberMe.
  ///
  /// In id, this message translates to:
  /// **'Ingat saya'**
  String get loginRememberMe;

  /// No description provided for @loginForgotPassword.
  ///
  /// In id, this message translates to:
  /// **'Lupa kata sandi?'**
  String get loginForgotPassword;

  /// No description provided for @loginSubmit.
  ///
  /// In id, this message translates to:
  /// **'Masuk'**
  String get loginSubmit;

  /// No description provided for @loginOrSignInWith.
  ///
  /// In id, this message translates to:
  /// **'atau'**
  String get loginOrSignInWith;

  /// No description provided for @loginWithGoogle.
  ///
  /// In id, this message translates to:
  /// **'Lanjut dengan Google'**
  String get loginWithGoogle;

  /// No description provided for @loginBrowseWithoutLogin.
  ///
  /// In id, this message translates to:
  /// **'Lewati'**
  String get loginBrowseWithoutLogin;

  /// No description provided for @loginNoAccount.
  ///
  /// In id, this message translates to:
  /// **'Belum punya akun?'**
  String get loginNoAccount;

  /// No description provided for @loginRegisterNow.
  ///
  /// In id, this message translates to:
  /// **'Daftar sekarang'**
  String get loginRegisterNow;

  /// No description provided for @registerTitle.
  ///
  /// In id, this message translates to:
  /// **'Buat Akun Baru'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Daftar untuk mulai merencanakan tripmu di Batam.'**
  String get registerSubtitle;

  /// No description provided for @registerNameLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama Lengkap'**
  String get registerNameLabel;

  /// No description provided for @registerNameHint.
  ///
  /// In id, this message translates to:
  /// **'cth. Dian Pratama'**
  String get registerNameHint;

  /// No description provided for @registerEmailLabel.
  ///
  /// In id, this message translates to:
  /// **'Alamat Email'**
  String get registerEmailLabel;

  /// No description provided for @registerEmailHint.
  ///
  /// In id, this message translates to:
  /// **'dian@example.com'**
  String get registerEmailHint;

  /// No description provided for @registerPasswordLabel.
  ///
  /// In id, this message translates to:
  /// **'Kata Sandi'**
  String get registerPasswordLabel;

  /// No description provided for @registerPasswordHint.
  ///
  /// In id, this message translates to:
  /// **'Minimal 8 karakter'**
  String get registerPasswordHint;

  /// No description provided for @registerPasswordRequirement.
  ///
  /// In id, this message translates to:
  /// **'Minimal 8 karakter'**
  String get registerPasswordRequirement;

  /// No description provided for @registerPasswordStrength.
  ///
  /// In id, this message translates to:
  /// **'Kekuatan Sandi'**
  String get registerPasswordStrength;

  /// No description provided for @registerPasswordWeak.
  ///
  /// In id, this message translates to:
  /// **'Lemah'**
  String get registerPasswordWeak;

  /// No description provided for @registerPasswordMedium.
  ///
  /// In id, this message translates to:
  /// **'Sedang'**
  String get registerPasswordMedium;

  /// No description provided for @registerPasswordStrong.
  ///
  /// In id, this message translates to:
  /// **'Kuat'**
  String get registerPasswordStrong;

  /// No description provided for @registerPasswordVeryStrong.
  ///
  /// In id, this message translates to:
  /// **'Sangat Kuat'**
  String get registerPasswordVeryStrong;

  /// No description provided for @registerConfirmPasswordLabel.
  ///
  /// In id, this message translates to:
  /// **'Konfirmasi Kata Sandi'**
  String get registerConfirmPasswordLabel;

  /// No description provided for @registerConfirmPasswordHint.
  ///
  /// In id, this message translates to:
  /// **'Masukkan ulang kata sandi'**
  String get registerConfirmPasswordHint;

  /// No description provided for @registerTermsPrefix.
  ///
  /// In id, this message translates to:
  /// **'Saya menyetujui '**
  String get registerTermsPrefix;

  /// No description provided for @registerTerms.
  ///
  /// In id, this message translates to:
  /// **'Syarat & Ketentuan'**
  String get registerTerms;

  /// No description provided for @registerTermsAnd.
  ///
  /// In id, this message translates to:
  /// **' serta '**
  String get registerTermsAnd;

  /// No description provided for @registerPrivacy.
  ///
  /// In id, this message translates to:
  /// **'Kebijakan Privasi'**
  String get registerPrivacy;

  /// No description provided for @registerTermsSuffix.
  ///
  /// In id, this message translates to:
  /// **' SmartTrip.'**
  String get registerTermsSuffix;

  /// No description provided for @registerSubmit.
  ///
  /// In id, this message translates to:
  /// **'Daftar Akun'**
  String get registerSubmit;

  /// No description provided for @registerAlreadyHaveAccount.
  ///
  /// In id, this message translates to:
  /// **'Sudah punya akun?'**
  String get registerAlreadyHaveAccount;

  /// No description provided for @registerSignIn.
  ///
  /// In id, this message translates to:
  /// **'Masuk'**
  String get registerSignIn;

  /// No description provided for @registerSuccessVerificationSent.
  ///
  /// In id, this message translates to:
  /// **'Silakan cek email Anda untuk verifikasi akun.'**
  String get registerSuccessVerificationSent;

  /// No description provided for @validationNameRequired.
  ///
  /// In id, this message translates to:
  /// **'Nama lengkap wajib diisi'**
  String get validationNameRequired;

  /// No description provided for @validationEmailRequired.
  ///
  /// In id, this message translates to:
  /// **'Email wajib diisi'**
  String get validationEmailRequired;

  /// No description provided for @validationEmailInvalid.
  ///
  /// In id, this message translates to:
  /// **'Format email tidak valid'**
  String get validationEmailInvalid;

  /// No description provided for @validationPasswordRequired.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi wajib diisi'**
  String get validationPasswordRequired;

  /// No description provided for @validationPasswordMinLength.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi minimal 8 karakter'**
  String get validationPasswordMinLength;

  /// No description provided for @validationConfirmPasswordRequired.
  ///
  /// In id, this message translates to:
  /// **'Konfirmasi kata sandi wajib diisi'**
  String get validationConfirmPasswordRequired;

  /// No description provided for @validationConfirmPasswordMismatch.
  ///
  /// In id, this message translates to:
  /// **'Konfirmasi kata sandi tidak cocok'**
  String get validationConfirmPasswordMismatch;

  /// No description provided for @validationTermsRequired.
  ///
  /// In id, this message translates to:
  /// **'Anda harus menyetujui Syarat & Ketentuan'**
  String get validationTermsRequired;

  /// No description provided for @errorNetwork.
  ///
  /// In id, this message translates to:
  /// **'Tidak dapat terhubung ke server. Periksa koneksi internetmu.'**
  String get errorNetwork;

  /// No description provided for @errorGeneric.
  ///
  /// In id, this message translates to:
  /// **'Terjadi kesalahan. Coba lagi.'**
  String get errorGeneric;

  /// No description provided for @errorGoogleNotConfigured.
  ///
  /// In id, this message translates to:
  /// **'Masuk dengan Google belum dikonfigurasi pada build ini.'**
  String get errorGoogleNotConfigured;

  /// No description provided for @actionRetry.
  ///
  /// In id, this message translates to:
  /// **'Coba Lagi'**
  String get actionRetry;

  /// No description provided for @actionBack.
  ///
  /// In id, this message translates to:
  /// **'Kembali'**
  String get actionBack;

  /// No description provided for @actionCancel.
  ///
  /// In id, this message translates to:
  /// **'Batal'**
  String get actionCancel;

  /// No description provided for @actionSave.
  ///
  /// In id, this message translates to:
  /// **'Simpan'**
  String get actionSave;

  /// No description provided for @catalogCreateTrip.
  ///
  /// In id, this message translates to:
  /// **'Buat Trip'**
  String get catalogCreateTrip;

  /// No description provided for @navHome.
  ///
  /// In id, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navWishlist.
  ///
  /// In id, this message translates to:
  /// **'Wishlist'**
  String get navWishlist;

  /// No description provided for @navTrips.
  ///
  /// In id, this message translates to:
  /// **'Trip Saya'**
  String get navTrips;

  /// No description provided for @navProfile.
  ///
  /// In id, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// No description provided for @catalogLogin.
  ///
  /// In id, this message translates to:
  /// **'Masuk'**
  String get catalogLogin;

  /// No description provided for @catalogEyebrow.
  ///
  /// In id, this message translates to:
  /// **'PANDUAN WISATA BATAM'**
  String get catalogEyebrow;

  /// No description provided for @catalogGreeting.
  ///
  /// In id, this message translates to:
  /// **'Halo, mau ke mana hari ini?'**
  String get catalogGreeting;

  /// No description provided for @catalogSearchHint.
  ///
  /// In id, this message translates to:
  /// **'Cari pantai, jembatan barelang, seafood...'**
  String get catalogSearchHint;

  /// No description provided for @catalogClearSearch.
  ///
  /// In id, this message translates to:
  /// **'Hapus pencarian'**
  String get catalogClearSearch;

  /// No description provided for @catalogFilterAll.
  ///
  /// In id, this message translates to:
  /// **'Semua'**
  String get catalogFilterAll;

  /// No description provided for @catalogFilterLodging.
  ///
  /// In id, this message translates to:
  /// **'Hotel'**
  String get catalogFilterLodging;

  /// No description provided for @catalogKecamatanAll.
  ///
  /// In id, this message translates to:
  /// **'Semua kecamatan'**
  String get catalogKecamatanAll;

  /// No description provided for @catalogKecamatanPick.
  ///
  /// In id, this message translates to:
  /// **'Pilih kecamatan'**
  String get catalogKecamatanPick;

  /// No description provided for @catalogKecamatanCount.
  ///
  /// In id, this message translates to:
  /// **'{count} tempat'**
  String catalogKecamatanCount(int count);

  /// No description provided for @catalogKecamatanLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Daftar kecamatan gagal dimuat.'**
  String get catalogKecamatanLoadFailed;

  /// No description provided for @catalogSectionKecamatan.
  ///
  /// In id, this message translates to:
  /// **'Destinasi di {kecamatan}'**
  String catalogSectionKecamatan(String kecamatan);

  /// No description provided for @catalogSectionInKecamatan.
  ///
  /// In id, this message translates to:
  /// **'{title} di {kecamatan}'**
  String catalogSectionInKecamatan(String title, String kecamatan);

  /// No description provided for @catalogSectionAll.
  ///
  /// In id, this message translates to:
  /// **'Destinasi di Batam'**
  String get catalogSectionAll;

  /// No description provided for @catalogSectionTopRated.
  ///
  /// In id, this message translates to:
  /// **'Rating tertinggi'**
  String get catalogSectionTopRated;

  /// No description provided for @catalogSectionSearch.
  ///
  /// In id, this message translates to:
  /// **'Hasil untuk \"{query}\"'**
  String catalogSectionSearch(String query);

  /// No description provided for @catalogFavoriteCount.
  ///
  /// In id, this message translates to:
  /// **'{count} Favorit'**
  String catalogFavoriteCount(int count);

  /// No description provided for @catalogNoReviews.
  ///
  /// In id, this message translates to:
  /// **'Belum ada ulasan'**
  String get catalogNoReviews;

  /// No description provided for @catalogPriceFreeLabel.
  ///
  /// In id, this message translates to:
  /// **'Tiket Masuk'**
  String get catalogPriceFreeLabel;

  /// No description provided for @catalogPriceFree.
  ///
  /// In id, this message translates to:
  /// **'Gratis'**
  String get catalogPriceFree;

  /// No description provided for @catalogPriceFromLabel.
  ///
  /// In id, this message translates to:
  /// **'Mulai dari'**
  String get catalogPriceFromLabel;

  /// No description provided for @catalogPriceUnknownLabel.
  ///
  /// In id, this message translates to:
  /// **'Harga'**
  String get catalogPriceUnknownLabel;

  /// No description provided for @catalogPriceUnknown.
  ///
  /// In id, this message translates to:
  /// **'Belum ada info'**
  String get catalogPriceUnknown;

  /// No description provided for @catalogTypeAttraction.
  ///
  /// In id, this message translates to:
  /// **'Wisata'**
  String get catalogTypeAttraction;

  /// No description provided for @catalogTypeCulinary.
  ///
  /// In id, this message translates to:
  /// **'Kuliner'**
  String get catalogTypeCulinary;

  /// No description provided for @catalogTypeLodging.
  ///
  /// In id, this message translates to:
  /// **'Hotel'**
  String get catalogTypeLodging;

  /// No description provided for @catalogSaveToWishlist.
  ///
  /// In id, this message translates to:
  /// **'Simpan ke wishlist'**
  String get catalogSaveToWishlist;

  /// No description provided for @catalogRemoveFromWishlist.
  ///
  /// In id, this message translates to:
  /// **'Hapus dari wishlist'**
  String get catalogRemoveFromWishlist;

  /// No description provided for @catalogWishlistFailed.
  ///
  /// In id, this message translates to:
  /// **'Wishlist gagal diperbarui. Coba lagi.'**
  String get catalogWishlistFailed;

  /// No description provided for @catalogEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada tempat di katalog.'**
  String get catalogEmpty;

  /// No description provided for @catalogNoResults.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada tempat yang cocok. Coba kata kunci atau kategori lain.'**
  String get catalogNoResults;

  /// No description provided for @tripStepLabel.
  ///
  /// In id, this message translates to:
  /// **'Langkah {step} dari {total}: {name}'**
  String tripStepLabel(int step, int total, String name);

  /// No description provided for @tripNameLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama Trip'**
  String get tripNameLabel;

  /// No description provided for @tripNameHint.
  ///
  /// In id, this message translates to:
  /// **'Biar mudah dikenali di Trip Tersimpan'**
  String get tripNameHint;

  /// No description provided for @tripNameDefault.
  ///
  /// In id, this message translates to:
  /// **'Trip Batam {dates}'**
  String tripNameDefault(String dates);

  /// No description provided for @tripHoursPerDay.
  ///
  /// In id, this message translates to:
  /// **'{hours} jam per hari'**
  String tripHoursPerDay(int hours);

  /// No description provided for @tripScheduleLabel.
  ///
  /// In id, this message translates to:
  /// **'Tanggal & durasi'**
  String get tripScheduleLabel;

  /// No description provided for @tripScheduleHint.
  ///
  /// In id, this message translates to:
  /// **'Ketuk tanggal mulai, lalu tanggal selesai.'**
  String get tripScheduleHint;

  /// No description provided for @tripDailyHoursLabel.
  ///
  /// In id, this message translates to:
  /// **'Jam jalan-jalan per hari'**
  String get tripDailyHoursLabel;

  /// No description provided for @tripDailyHoursHint.
  ///
  /// In id, this message translates to:
  /// **'Pilih rekomendasi atau atur sendiri.'**
  String get tripDailyHoursHint;

  /// No description provided for @tripShortDayWarning.
  ///
  /// In id, this message translates to:
  /// **'Kurang dari 4 jam: tiap hari hanya muat sedikit tempat.'**
  String get tripShortDayWarning;

  /// No description provided for @tripStartDateShort.
  ///
  /// In id, this message translates to:
  /// **'Mulai'**
  String get tripStartDateShort;

  /// No description provided for @tripEndDateShort.
  ///
  /// In id, this message translates to:
  /// **'Selesai'**
  String get tripEndDateShort;

  /// No description provided for @tripBudgetPerDay.
  ///
  /// In id, this message translates to:
  /// **'≈ Rp{amount} per hari'**
  String tripBudgetPerDay(String amount);

  /// No description provided for @tripSetupHeader.
  ///
  /// In id, this message translates to:
  /// **'Atur Trip'**
  String get tripSetupHeader;

  /// No description provided for @tripDays.
  ///
  /// In id, this message translates to:
  /// **'{count} Hari'**
  String tripDays(int count);

  /// No description provided for @tripDurationLongWarning.
  ///
  /// In id, this message translates to:
  /// **'Lebih dari 7 hari boleh, tapi pilihan tempat di Batam bisa mulai terasa berulang.'**
  String get tripDurationLongWarning;

  /// No description provided for @tripBudgetLabel.
  ///
  /// In id, this message translates to:
  /// **'Estimasi Anggaran per Orang'**
  String get tripBudgetLabel;

  /// No description provided for @tripBudgetHint.
  ///
  /// In id, this message translates to:
  /// **'Eksklusi tiket penerbangan utama'**
  String get tripBudgetHint;

  /// No description provided for @tripBudgetEconomy.
  ///
  /// In id, this message translates to:
  /// **'Ekonomis'**
  String get tripBudgetEconomy;

  /// No description provided for @tripBudgetEconomyRange.
  ///
  /// In id, this message translates to:
  /// **'< 1 Jt'**
  String get tripBudgetEconomyRange;

  /// No description provided for @tripBudgetStandard.
  ///
  /// In id, this message translates to:
  /// **'Standar'**
  String get tripBudgetStandard;

  /// No description provided for @tripBudgetStandardRange.
  ///
  /// In id, this message translates to:
  /// **'1 - 2.5 Jt'**
  String get tripBudgetStandardRange;

  /// No description provided for @tripBudgetPremium.
  ///
  /// In id, this message translates to:
  /// **'Premium'**
  String get tripBudgetPremium;

  /// No description provided for @tripBudgetPremiumRange.
  ///
  /// In id, this message translates to:
  /// **'> 2.5 Jt'**
  String get tripBudgetPremiumRange;

  /// No description provided for @validationBudgetRequired.
  ///
  /// In id, this message translates to:
  /// **'Anggaran harus lebih dari 0'**
  String get validationBudgetRequired;

  /// No description provided for @tripTimeZone.
  ///
  /// In id, this message translates to:
  /// **'WIB'**
  String get tripTimeZone;

  /// No description provided for @validationEndTimeAfterStart.
  ///
  /// In id, this message translates to:
  /// **'Jam selesai harus setelah jam mulai'**
  String get validationEndTimeAfterStart;

  /// No description provided for @tripSetupNext.
  ///
  /// In id, this message translates to:
  /// **'Lanjut ke wishlist'**
  String get tripSetupNext;

  /// No description provided for @tripCancelTitle.
  ///
  /// In id, this message translates to:
  /// **'Batalkan pembuatan trip?'**
  String get tripCancelTitle;

  /// No description provided for @tripCancelBody.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan yang belum disimpan akan hilang.'**
  String get tripCancelBody;

  /// No description provided for @tripCancelStay.
  ///
  /// In id, this message translates to:
  /// **'Lanjut Mengisi'**
  String get tripCancelStay;

  /// No description provided for @tripCancelConfirm.
  ///
  /// In id, this message translates to:
  /// **'Batalkan'**
  String get tripCancelConfirm;

  /// No description provided for @tripWishlistSearchHint.
  ///
  /// In id, this message translates to:
  /// **'Cari pantai, kuliner, museum...'**
  String get tripWishlistSearchHint;

  /// No description provided for @tripWishlistNoResults.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada tempat yang cocok.'**
  String get tripWishlistNoResults;

  /// No description provided for @tripWishlistPin.
  ///
  /// In id, this message translates to:
  /// **'Pin di peta'**
  String get tripWishlistPin;

  /// No description provided for @tripWishlistRemove.
  ///
  /// In id, this message translates to:
  /// **'Hapus {name} dari wishlist trip'**
  String tripWishlistRemove(String name);

  /// No description provided for @tripWishlistVisitLengthHint.
  ///
  /// In id, this message translates to:
  /// **'Berapa lama kamu di tempat ini?'**
  String get tripWishlistVisitLengthHint;

  /// No description provided for @tripWishlistSave.
  ///
  /// In id, this message translates to:
  /// **'Simpan'**
  String get tripWishlistSave;

  /// No description provided for @tripWishlistSummaryPlaces.
  ///
  /// In id, this message translates to:
  /// **'Tempat'**
  String get tripWishlistSummaryPlaces;

  /// No description provided for @tripWishlistSummaryVisit.
  ///
  /// In id, this message translates to:
  /// **'Total kunjungan'**
  String get tripWishlistSummaryVisit;

  /// No description provided for @tripWishlistHours.
  ///
  /// In id, this message translates to:
  /// **'±{hours} jam'**
  String tripWishlistHours(String hours);

  /// No description provided for @tripWishlistActionFailed.
  ///
  /// In id, this message translates to:
  /// **'Wishlist trip gagal diperbarui, coba lagi.'**
  String get tripWishlistActionFailed;

  /// No description provided for @tripWishlistPicked.
  ///
  /// In id, this message translates to:
  /// **'Terpilih'**
  String get tripWishlistPicked;

  /// No description provided for @tripWishlistPageTitle.
  ///
  /// In id, this message translates to:
  /// **'Tambahkan Tempat Favoritmu'**
  String get tripWishlistPageTitle;

  /// No description provided for @tripWishlistPageSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Ketuk tempat yang wajib dikunjungi dalam liburan ini (opsional).'**
  String get tripWishlistPageSubtitle;

  /// No description provided for @tripWishlistPins.
  ///
  /// In id, this message translates to:
  /// **'Pin sendiri'**
  String get tripWishlistPins;

  /// No description provided for @tripWishlistHeader.
  ///
  /// In id, this message translates to:
  /// **'Susun Wishlist'**
  String get tripWishlistHeader;

  /// No description provided for @tripWishlistNext.
  ///
  /// In id, this message translates to:
  /// **'Lanjut ke Minat & Prioritas (3/4)'**
  String get tripWishlistNext;

  /// No description provided for @tripPreferencesHeader.
  ///
  /// In id, this message translates to:
  /// **'Pilih Minat dan Prioritas'**
  String get tripPreferencesHeader;

  /// No description provided for @tripPreferencesStepName.
  ///
  /// In id, this message translates to:
  /// **'Preferensi & Prioritas'**
  String get tripPreferencesStepName;

  /// No description provided for @tripPreferencesTitle.
  ///
  /// In id, this message translates to:
  /// **'Sesuaikan Karakter Trip-mu'**
  String get tripPreferencesTitle;

  /// No description provided for @tripPreferencesSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Algoritma cerdas kami akan mengoptimalkan rute sesuai bobot preferensimu.'**
  String get tripPreferencesSubtitle;

  /// No description provided for @tripInterestTitle.
  ///
  /// In id, this message translates to:
  /// **'Minat untuk Trip Ini'**
  String get tripInterestTitle;

  /// No description provided for @tripInterestHint.
  ///
  /// In id, this message translates to:
  /// **'Kategori yang diprioritaskan dalam trip ini:'**
  String get tripInterestHint;

  /// No description provided for @validationInterestRequired.
  ///
  /// In id, this message translates to:
  /// **'Pilih minimal 1 kategori'**
  String get validationInterestRequired;

  /// No description provided for @tripPriorityTitle.
  ///
  /// In id, this message translates to:
  /// **'Apa yang Paling Penting Buatmu?'**
  String get tripPriorityTitle;

  /// No description provided for @tripPriorityHint.
  ///
  /// In id, this message translates to:
  /// **'Geser slider untuk mengatur prioritas komputasi rute.'**
  String get tripPriorityHint;

  /// No description provided for @tripPriorityInterest.
  ///
  /// In id, this message translates to:
  /// **'Kesesuaian Minat Wisata'**
  String get tripPriorityInterest;

  /// No description provided for @tripPriorityInterestMin.
  ///
  /// In id, this message translates to:
  /// **'Eksplorasi Acak'**
  String get tripPriorityInterestMin;

  /// No description provided for @tripPriorityInterestMax.
  ///
  /// In id, this message translates to:
  /// **'Fokus Minat 100%'**
  String get tripPriorityInterestMax;

  /// No description provided for @tripPriorityDistance.
  ///
  /// In id, this message translates to:
  /// **'Jarak / Waktu Perjalanan'**
  String get tripPriorityDistance;

  /// No description provided for @tripPriorityDistanceMin.
  ///
  /// In id, this message translates to:
  /// **'Bebas Keliling'**
  String get tripPriorityDistanceMin;

  /// No description provided for @tripPriorityDistanceMax.
  ///
  /// In id, this message translates to:
  /// **'Paling Cepat'**
  String get tripPriorityDistanceMax;

  /// No description provided for @tripPriorityBudget.
  ///
  /// In id, this message translates to:
  /// **'Kepatuhan Anggaran'**
  String get tripPriorityBudget;

  /// No description provided for @tripPriorityBudgetMin.
  ///
  /// In id, this message translates to:
  /// **'Fleksibel Pengeluaran'**
  String get tripPriorityBudgetMin;

  /// No description provided for @tripPriorityBudgetMax.
  ///
  /// In id, this message translates to:
  /// **'Ketat di Bawah Plafon'**
  String get tripPriorityBudgetMax;

  /// No description provided for @tripPriorityRating.
  ///
  /// In id, this message translates to:
  /// **'Rating & Ulasan Terbaik'**
  String get tripPriorityRating;

  /// No description provided for @tripPriorityRatingMin.
  ///
  /// In id, this message translates to:
  /// **'Spot Hidden Gem'**
  String get tripPriorityRatingMin;

  /// No description provided for @tripPriorityRatingMax.
  ///
  /// In id, this message translates to:
  /// **'Top Verified Only'**
  String get tripPriorityRatingMax;

  /// No description provided for @tripPriorityValue.
  ///
  /// In id, this message translates to:
  /// **'{value}/10 ({level})'**
  String tripPriorityValue(int value, String level);

  /// No description provided for @tripPriorityLevelLow.
  ///
  /// In id, this message translates to:
  /// **'Rendah'**
  String get tripPriorityLevelLow;

  /// No description provided for @tripPriorityLevelMedium.
  ///
  /// In id, this message translates to:
  /// **'Sedang'**
  String get tripPriorityLevelMedium;

  /// No description provided for @tripPriorityLevelHigh.
  ///
  /// In id, this message translates to:
  /// **'Prioritas'**
  String get tripPriorityLevelHigh;

  /// No description provided for @tripPriorityLevelVeryHigh.
  ///
  /// In id, this message translates to:
  /// **'Sangat Prioritas'**
  String get tripPriorityLevelVeryHigh;

  /// No description provided for @tripSaveDefaultTitle.
  ///
  /// In id, this message translates to:
  /// **'Simpan sebagai preferensi default profil saya'**
  String get tripSaveDefaultTitle;

  /// No description provided for @tripSaveDefaultHint.
  ///
  /// In id, this message translates to:
  /// **'Diterapkan otomatis untuk perencanaan rute berikutnya'**
  String get tripSaveDefaultHint;

  /// No description provided for @tripPreferencesNext.
  ///
  /// In id, this message translates to:
  /// **'Lanjut ke Pilih Hotel (4/4)'**
  String get tripPreferencesNext;

  /// No description provided for @tripHotelHeader.
  ///
  /// In id, this message translates to:
  /// **'Pilih Hotel'**
  String get tripHotelHeader;

  /// No description provided for @tripHotelBadge.
  ///
  /// In id, this message translates to:
  /// **'Penentu Titik Berangkat & Pulang'**
  String get tripHotelBadge;

  /// No description provided for @tripHotelTitle.
  ///
  /// In id, this message translates to:
  /// **'Pilih Titik Menginap / Hotel'**
  String get tripHotelTitle;

  /// No description provided for @tripHotelSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Titik hotel menjadi acuan titik awal keberangkatan dan kepulangan harianmu agar rute keliling Batam seimbang.'**
  String get tripHotelSubtitle;

  /// No description provided for @tripHotelSearchHint.
  ///
  /// In id, this message translates to:
  /// **'Cari nama hotel atau resort di Batam...'**
  String get tripHotelSearchHint;

  /// No description provided for @tripHotelTabRecommended.
  ///
  /// In id, this message translates to:
  /// **'Rekomendasi Cerdas'**
  String get tripHotelTabRecommended;

  /// No description provided for @tripHotelTabSearch.
  ///
  /// In id, this message translates to:
  /// **'Cari Semua Hotel'**
  String get tripHotelTabSearch;

  /// No description provided for @tripHotelRecommendedTitle.
  ///
  /// In id, this message translates to:
  /// **'{count} Hotel Rekomendasi'**
  String tripHotelRecommendedTitle(int count);

  /// No description provided for @tripHotelRecommendedBadge.
  ///
  /// In id, this message translates to:
  /// **'Paling Cocok'**
  String get tripHotelRecommendedBadge;

  /// No description provided for @tripHotelRecommendedHint.
  ///
  /// In id, this message translates to:
  /// **'Disesuaikan dengan minat dan anggaran trip-mu'**
  String get tripHotelRecommendedHint;

  /// No description provided for @tripHotelRank.
  ///
  /// In id, this message translates to:
  /// **'Rekomendasi #{rank}'**
  String tripHotelRank(int rank);

  /// No description provided for @tripHotelSelect.
  ///
  /// In id, this message translates to:
  /// **'Pilih Hotel Ini'**
  String get tripHotelSelect;

  /// No description provided for @tripHotelSelected.
  ///
  /// In id, this message translates to:
  /// **'Hotel Dipilih'**
  String get tripHotelSelected;

  /// No description provided for @tripHotelNoRecommendation.
  ///
  /// In id, this message translates to:
  /// **'Belum ada rekomendasi hotel. Cari hotel atau tambah manual.'**
  String get tripHotelNoRecommendation;

  /// No description provided for @tripHotelNoResult.
  ///
  /// In id, this message translates to:
  /// **'Hotel tidak ditemukan.'**
  String get tripHotelNoResult;

  /// No description provided for @tripHotelManual.
  ///
  /// In id, this message translates to:
  /// **'Tidak menemukan hotelmu? Tambah hotel manual di peta'**
  String get tripHotelManual;

  /// No description provided for @tripHotelInfoTitle.
  ///
  /// In id, this message translates to:
  /// **'Optimalisasi Navigasi Harian'**
  String get tripHotelInfoTitle;

  /// No description provided for @tripHotelInfoBody.
  ///
  /// In id, this message translates to:
  /// **'Hotel yang kamu pilih menjadi titik awal dan akhir rute setiap hari.'**
  String get tripHotelInfoBody;

  /// No description provided for @tripHotelSelectedLabel.
  ///
  /// In id, this message translates to:
  /// **'Titik Terpilih:'**
  String get tripHotelSelectedLabel;

  /// No description provided for @tripHotelNoneSelected.
  ///
  /// In id, this message translates to:
  /// **'Belum dipilih'**
  String get tripHotelNoneSelected;

  /// No description provided for @tripGenerateButton.
  ///
  /// In id, this message translates to:
  /// **'Buat Itinerary Cerdas Sekarang'**
  String get tripGenerateButton;

  /// No description provided for @tripGenerateHint.
  ///
  /// In id, this message translates to:
  /// **'SmartTrip akan menghitung rute, jam buka, dan durasi kunjungan.'**
  String get tripGenerateHint;

  /// No description provided for @mapPickerTitle.
  ///
  /// In id, this message translates to:
  /// **'Pilih Lokasi di Peta'**
  String get mapPickerTitle;

  /// No description provided for @mapPickerHint.
  ///
  /// In id, this message translates to:
  /// **'Ketuk peta untuk menaruh titik lokasi'**
  String get mapPickerHint;

  /// No description provided for @mapPickerPinRequired.
  ///
  /// In id, this message translates to:
  /// **'Ketuk peta untuk memilih lokasi terlebih dahulu'**
  String get mapPickerPinRequired;

  /// No description provided for @mapPickerNameLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama Tempat'**
  String get mapPickerNameLabel;

  /// No description provided for @mapPickerNameHint.
  ///
  /// In id, this message translates to:
  /// **'cth. Hotel Harmoni'**
  String get mapPickerNameHint;

  /// No description provided for @validationPlaceNameRequired.
  ///
  /// In id, this message translates to:
  /// **'Nama tempat wajib diisi'**
  String get validationPlaceNameRequired;

  /// No description provided for @generateTitle.
  ///
  /// In id, this message translates to:
  /// **'Menyusun Perjalanan Terbaikmu'**
  String get generateTitle;

  /// No description provided for @generateFailedTitle.
  ///
  /// In id, this message translates to:
  /// **'Itinerary gagal dibuat'**
  String get generateFailedTitle;

  /// No description provided for @generateStepCandidates.
  ///
  /// In id, this message translates to:
  /// **'Mengumpulkan tempat wishlist & rekomendasi'**
  String get generateStepCandidates;

  /// No description provided for @generateStepCandidatesHint.
  ///
  /// In id, this message translates to:
  /// **'Mencocokkan minat dan anggaranmu'**
  String get generateStepCandidatesHint;

  /// No description provided for @generateStepRoute.
  ///
  /// In id, this message translates to:
  /// **'Menghitung estimasi rute antar tempat'**
  String get generateStepRoute;

  /// No description provided for @generateStepRouteHint.
  ///
  /// In id, this message translates to:
  /// **'Mengurutkan kunjungan dari hotel'**
  String get generateStepRouteHint;

  /// No description provided for @generateStepSchedule.
  ///
  /// In id, this message translates to:
  /// **'Menyesuaikan jadwal dengan jam buka'**
  String get generateStepSchedule;

  /// No description provided for @generateStepScheduleHint.
  ///
  /// In id, this message translates to:
  /// **'Memastikan tiap hari muat di jam jalan-jalanmu'**
  String get generateStepScheduleHint;

  /// No description provided for @generateStage.
  ///
  /// In id, this message translates to:
  /// **'TAHAP AKHIR KURASI'**
  String get generateStage;

  /// No description provided for @itineraryHeader.
  ///
  /// In id, this message translates to:
  /// **'Trip Saya'**
  String get itineraryHeader;

  /// No description provided for @itineraryDayTab.
  ///
  /// In id, this message translates to:
  /// **'Hari {day} ({date})'**
  String itineraryDayTab(int day, String date);

  /// No description provided for @itineraryRecommended.
  ///
  /// In id, this message translates to:
  /// **'Rekomendasi'**
  String get itineraryRecommended;

  /// No description provided for @itineraryFromWishlist.
  ///
  /// In id, this message translates to:
  /// **'Dari Wishlist'**
  String get itineraryFromWishlist;

  /// No description provided for @itineraryVisitMinutes.
  ///
  /// In id, this message translates to:
  /// **'{minutes} menit'**
  String itineraryVisitMinutes(int minutes);

  /// No description provided for @itineraryDistance.
  ///
  /// In id, this message translates to:
  /// **'± {km} km dari tempat sebelumnya'**
  String itineraryDistance(String km);

  /// No description provided for @itineraryVisited.
  ///
  /// In id, this message translates to:
  /// **'Sudah dikunjungi'**
  String get itineraryVisited;

  /// No description provided for @itineraryOpenMap.
  ///
  /// In id, this message translates to:
  /// **'Buka Rute Peta Live'**
  String get itineraryOpenMap;

  /// No description provided for @itineraryEmpty.
  ///
  /// In id, this message translates to:
  /// **'Itinerary belum dibuat untuk trip ini.'**
  String get itineraryEmpty;

  /// No description provided for @itineraryGenerateNow.
  ///
  /// In id, this message translates to:
  /// **'Buat Itinerary'**
  String get itineraryGenerateNow;

  /// No description provided for @itineraryDayEmpty.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada tempat yang muat di hari ini.'**
  String get itineraryDayEmpty;

  /// No description provided for @itineraryOverpacked.
  ///
  /// In id, this message translates to:
  /// **'Jadwal hari ini cukup padat, pertimbangkan mengganti satu tempat.'**
  String get itineraryOverpacked;

  /// No description provided for @itineraryShortOfPlaces.
  ///
  /// In id, this message translates to:
  /// **'Tempat yang cocok kurang untuk mengisi hari ini.'**
  String get itineraryShortOfPlaces;

  /// No description provided for @itineraryDroppedWishlist.
  ///
  /// In id, this message translates to:
  /// **'{count} tempat wishlist tidak muat dan dilewati.'**
  String itineraryDroppedWishlist(int count);

  /// No description provided for @itineraryClosedWishlist.
  ///
  /// In id, this message translates to:
  /// **'{count} tempat wishlist tutup di semua hari trip dan dilewati.'**
  String itineraryClosedWishlist(int count);

  /// No description provided for @itineraryStartFrom.
  ///
  /// In id, this message translates to:
  /// **'Berangkat dari {name}'**
  String itineraryStartFrom(String name);

  /// No description provided for @itineraryDayShort.
  ///
  /// In id, this message translates to:
  /// **'Hari {day}'**
  String itineraryDayShort(int day);

  /// No description provided for @itineraryStopsCount.
  ///
  /// In id, this message translates to:
  /// **'{count} tempat'**
  String itineraryStopsCount(int count);

  /// No description provided for @itineraryUnknownPlace.
  ///
  /// In id, this message translates to:
  /// **'Tempat tidak tersedia'**
  String get itineraryUnknownPlace;

  /// No description provided for @liveMapTitle.
  ///
  /// In id, this message translates to:
  /// **'Pelacakan Trip'**
  String get liveMapTitle;

  /// No description provided for @liveMapStartDay.
  ///
  /// In id, this message translates to:
  /// **'Mulai Hari Ini'**
  String get liveMapStartDay;

  /// No description provided for @liveMapTrackingActive.
  ///
  /// In id, this message translates to:
  /// **'Tracking aktif'**
  String get liveMapTrackingActive;

  /// No description provided for @liveMapLocating.
  ///
  /// In id, this message translates to:
  /// **'Mencari lokasi...'**
  String get liveMapLocating;

  /// No description provided for @liveMapTrackingOff.
  ///
  /// In id, this message translates to:
  /// **'Tracking belum aktif'**
  String get liveMapTrackingOff;

  /// No description provided for @liveMapCenter.
  ///
  /// In id, this message translates to:
  /// **'Pusatkan lokasi'**
  String get liveMapCenter;

  /// No description provided for @liveMapArrived.
  ///
  /// In id, this message translates to:
  /// **'Kamu sudah tiba di lokasi tujuan!'**
  String get liveMapArrived;

  /// No description provided for @liveMapAutoCheckIn.
  ///
  /// In id, this message translates to:
  /// **'Auto Check-in ✓'**
  String get liveMapAutoCheckIn;

  /// No description provided for @liveMapMarkVisited.
  ///
  /// In id, this message translates to:
  /// **'Selesai Dikunjungi'**
  String get liveMapMarkVisited;

  /// No description provided for @liveMapUnmarkVisited.
  ///
  /// In id, this message translates to:
  /// **'Batalkan Tanda'**
  String get liveMapUnmarkVisited;

  /// No description provided for @liveMapNavigate.
  ///
  /// In id, this message translates to:
  /// **'Buka Navigasi'**
  String get liveMapNavigate;

  /// No description provided for @liveMapStopsTitle.
  ///
  /// In id, this message translates to:
  /// **'Rangkaian Kunjungan Hari Ini'**
  String get liveMapStopsTitle;

  /// No description provided for @liveMapStopsCount.
  ///
  /// In id, this message translates to:
  /// **'{count} Destinasi'**
  String liveMapStopsCount(int count);

  /// No description provided for @liveMapStopVisited.
  ///
  /// In id, this message translates to:
  /// **'Selesai'**
  String get liveMapStopVisited;

  /// No description provided for @liveMapStopNext.
  ///
  /// In id, this message translates to:
  /// **'Tujuan berikutnya'**
  String get liveMapStopNext;

  /// No description provided for @liveMapStopPending.
  ///
  /// In id, this message translates to:
  /// **'Belum dikunjungi'**
  String get liveMapStopPending;

  /// No description provided for @liveMapNextBadge.
  ///
  /// In id, this message translates to:
  /// **'Berikutnya'**
  String get liveMapNextBadge;

  /// No description provided for @liveMapAllocation.
  ///
  /// In id, this message translates to:
  /// **'Alokasi {minutes} mnt'**
  String liveMapAllocation(int minutes);

  /// No description provided for @liveMapHotel.
  ///
  /// In id, this message translates to:
  /// **'Hotel'**
  String get liveMapHotel;

  /// No description provided for @liveMapLongPressHint.
  ///
  /// In id, this message translates to:
  /// **'Tekan lama penanda atau daftar tempat untuk menandai/membatalkan kunjungan.'**
  String get liveMapLongPressHint;

  /// No description provided for @liveMapPermissionDenied.
  ///
  /// In id, this message translates to:
  /// **'Izin lokasi ditolak. Kamu tetap bisa menandai kunjungan secara manual.'**
  String get liveMapPermissionDenied;

  /// No description provided for @liveMapLocationServiceOff.
  ///
  /// In id, this message translates to:
  /// **'Layanan lokasi (GPS) mati. Nyalakan untuk pelacakan otomatis.'**
  String get liveMapLocationServiceOff;

  /// No description provided for @liveMapVisitQueued.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada koneksi. Tanda kunjungan disimpan dan dikirim otomatis nanti.'**
  String get liveMapVisitQueued;

  /// No description provided for @notificationChannelName.
  ///
  /// In id, this message translates to:
  /// **'Kedatangan di Tempat Wisata'**
  String get notificationChannelName;

  /// No description provided for @notificationChannelDescription.
  ///
  /// In id, this message translates to:
  /// **'Pemberitahuan saat kamu tiba di tempat dalam itinerary hari ini.'**
  String get notificationChannelDescription;

  /// No description provided for @notificationArrivedTitle.
  ///
  /// In id, this message translates to:
  /// **'Kamu sudah tiba di {name}'**
  String notificationArrivedTitle(String name);

  /// No description provided for @notificationArrivedBody.
  ///
  /// In id, this message translates to:
  /// **'Kunjunganmu otomatis ditandai. Selamat menikmati!'**
  String get notificationArrivedBody;

  /// No description provided for @detailTitle.
  ///
  /// In id, this message translates to:
  /// **'Detail Destinasi'**
  String get detailTitle;

  /// No description provided for @detailFactVisit.
  ///
  /// In id, this message translates to:
  /// **'Lama kunjungan'**
  String get detailFactVisit;

  /// No description provided for @detailFactDistance.
  ///
  /// In id, this message translates to:
  /// **'Jarak'**
  String get detailFactDistance;

  /// No description provided for @detailVisitMinutes.
  ///
  /// In id, this message translates to:
  /// **'±{minutes} menit'**
  String detailVisitMinutes(int minutes);

  /// No description provided for @detailVisitHours.
  ///
  /// In id, this message translates to:
  /// **'±{hours} jam'**
  String detailVisitHours(String hours);

  /// No description provided for @detailAbout.
  ///
  /// In id, this message translates to:
  /// **'Tentang'**
  String get detailAbout;

  /// No description provided for @detailReadMore.
  ///
  /// In id, this message translates to:
  /// **'Baca selengkapnya'**
  String get detailReadMore;

  /// No description provided for @detailReadLess.
  ///
  /// In id, this message translates to:
  /// **'Tampilkan lebih sedikit'**
  String get detailReadLess;

  /// No description provided for @detailOpenMaps.
  ///
  /// In id, this message translates to:
  /// **'Buka Maps'**
  String get detailOpenMaps;

  /// No description provided for @detailReviews.
  ///
  /// In id, this message translates to:
  /// **'Ulasan'**
  String get detailReviews;

  /// No description provided for @detailSeeAllReviews.
  ///
  /// In id, this message translates to:
  /// **'Lihat semua'**
  String get detailSeeAllReviews;

  /// No description provided for @detailShowFewerReviews.
  ///
  /// In id, this message translates to:
  /// **'Lebih sedikit'**
  String get detailShowFewerReviews;

  /// No description provided for @detailReviewCount.
  ///
  /// In id, this message translates to:
  /// **'{count} ulasan'**
  String detailReviewCount(String count);

  /// No description provided for @detailNoReviews.
  ///
  /// In id, this message translates to:
  /// **'Belum ada ulasan untuk tempat ini.'**
  String get detailNoReviews;

  /// No description provided for @detailToday.
  ///
  /// In id, this message translates to:
  /// **'Hari ini'**
  String get detailToday;

  /// No description provided for @detailYesterday.
  ///
  /// In id, this message translates to:
  /// **'Kemarin'**
  String get detailYesterday;

  /// No description provided for @detailDaysAgo.
  ///
  /// In id, this message translates to:
  /// **'{days} hari lalu'**
  String detailDaysAgo(int days);

  /// No description provided for @detailAddToTrip.
  ///
  /// In id, this message translates to:
  /// **'Tambah ke Trip'**
  String get detailAddToTrip;

  /// No description provided for @detailChooseTrip.
  ///
  /// In id, this message translates to:
  /// **'Tambah ke trip mana?'**
  String get detailChooseTrip;

  /// No description provided for @detailTripMeta.
  ///
  /// In id, this message translates to:
  /// **'{days} hari · {date}'**
  String detailTripMeta(int days, String date);

  /// No description provided for @detailNoTrips.
  ///
  /// In id, this message translates to:
  /// **'Kamu belum punya trip. Buat dulu, lalu tempat ini bisa ditambahkan.'**
  String get detailNoTrips;

  /// No description provided for @detailTripFinished.
  ///
  /// In id, this message translates to:
  /// **'Trip sudah selesai'**
  String get detailTripFinished;

  /// No description provided for @detailTripHasItinerary.
  ///
  /// In id, this message translates to:
  /// **'Itinerary sudah dibuat'**
  String get detailTripHasItinerary;

  /// No description provided for @detailNewTrip.
  ///
  /// In id, this message translates to:
  /// **'Buat trip baru'**
  String get detailNewTrip;

  /// No description provided for @detailAddedToTrip.
  ///
  /// In id, this message translates to:
  /// **'Ditambahkan ke wishlist {title}.'**
  String detailAddedToTrip(String title);

  /// No description provided for @detailAlreadyInTrip.
  ///
  /// In id, this message translates to:
  /// **'Sudah ada di wishlist {title}.'**
  String detailAlreadyInTrip(String title);

  /// No description provided for @detailLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Detail tempat gagal dimuat.'**
  String get detailLoadFailed;

  /// No description provided for @detailFactHoursToday.
  ///
  /// In id, this message translates to:
  /// **'Jam buka hari ini'**
  String get detailFactHoursToday;

  /// No description provided for @detailHoursUnknown.
  ///
  /// In id, this message translates to:
  /// **'Belum ada info'**
  String get detailHoursUnknown;

  /// No description provided for @detailHoursClosedToday.
  ///
  /// In id, this message translates to:
  /// **'Tutup hari ini'**
  String get detailHoursClosedToday;

  /// No description provided for @detailHoursClosed.
  ///
  /// In id, this message translates to:
  /// **'Tutup'**
  String get detailHoursClosed;

  /// No description provided for @detailHoursAllDay.
  ///
  /// In id, this message translates to:
  /// **'Buka 24 jam'**
  String get detailHoursAllDay;

  /// No description provided for @detailOpenNow.
  ///
  /// In id, this message translates to:
  /// **'Sedang buka'**
  String get detailOpenNow;

  /// No description provided for @detailClosedNow.
  ///
  /// In id, this message translates to:
  /// **'Sedang tutup'**
  String get detailClosedNow;

  /// No description provided for @detailOpeningHours.
  ///
  /// In id, this message translates to:
  /// **'Jam Operasional'**
  String get detailOpeningHours;

  /// No description provided for @detailEveryDay.
  ///
  /// In id, this message translates to:
  /// **'Setiap hari'**
  String get detailEveryDay;

  /// No description provided for @detailFactArea.
  ///
  /// In id, this message translates to:
  /// **'Area'**
  String get detailFactArea;

  /// No description provided for @detailAreaOutdoor.
  ///
  /// In id, this message translates to:
  /// **'Luar ruangan'**
  String get detailAreaOutdoor;

  /// No description provided for @detailAreaIndoor.
  ///
  /// In id, this message translates to:
  /// **'Dalam ruangan'**
  String get detailAreaIndoor;

  /// No description provided for @profileInterests.
  ///
  /// In id, this message translates to:
  /// **'Minat kamu'**
  String get profileInterests;

  /// No description provided for @profileInterestsHint.
  ///
  /// In id, this message translates to:
  /// **'Dipilih otomatis setiap buat trip baru.'**
  String get profileInterestsHint;

  /// No description provided for @profilePriorities.
  ///
  /// In id, this message translates to:
  /// **'Prioritas rute'**
  String get profilePriorities;

  /// No description provided for @profileWeightInterest.
  ///
  /// In id, this message translates to:
  /// **'Sesuai minat'**
  String get profileWeightInterest;

  /// No description provided for @profileWeightInterestHint.
  ///
  /// In id, this message translates to:
  /// **'Utamakan tempat dengan kategori pilihanmu'**
  String get profileWeightInterestHint;

  /// No description provided for @profileWeightDistance.
  ///
  /// In id, this message translates to:
  /// **'Jarak & waktu tempuh'**
  String get profileWeightDistance;

  /// No description provided for @profileWeightDistanceHint.
  ///
  /// In id, this message translates to:
  /// **'Utamakan tempat yang berdekatan'**
  String get profileWeightDistanceHint;

  /// No description provided for @profileWeightBudget.
  ///
  /// In id, this message translates to:
  /// **'Hemat biaya'**
  String get profileWeightBudget;

  /// No description provided for @profileWeightBudgetHint.
  ///
  /// In id, this message translates to:
  /// **'Utamakan tempat murah atau gratis'**
  String get profileWeightBudgetHint;

  /// No description provided for @profileWeightRating.
  ///
  /// In id, this message translates to:
  /// **'Rating tempat'**
  String get profileWeightRating;

  /// No description provided for @profileWeightRatingHint.
  ///
  /// In id, this message translates to:
  /// **'Utamakan tempat dengan ulasan bagus'**
  String get profileWeightRatingHint;

  /// No description provided for @profileNeedInterest.
  ///
  /// In id, this message translates to:
  /// **'Pilih minimal satu minat.'**
  String get profileNeedInterest;

  /// No description provided for @profileLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Preferensi gagal dimuat.'**
  String get profileLoadFailed;

  /// No description provided for @profileChangePassword.
  ///
  /// In id, this message translates to:
  /// **'Ganti kata sandi'**
  String get profileChangePassword;

  /// No description provided for @profileLanguage.
  ///
  /// In id, this message translates to:
  /// **'Bahasa'**
  String get profileLanguage;

  /// No description provided for @profileLanguageName.
  ///
  /// In id, this message translates to:
  /// **'Indonesia'**
  String get profileLanguageName;

  /// No description provided for @profileLogout.
  ///
  /// In id, this message translates to:
  /// **'Keluar'**
  String get profileLogout;

  /// No description provided for @profileLogoutTitle.
  ///
  /// In id, this message translates to:
  /// **'Keluar dari akun?'**
  String get profileLogoutTitle;

  /// No description provided for @profileLogoutBody.
  ///
  /// In id, this message translates to:
  /// **'Kamu perlu masuk lagi untuk membuka trip-mu.'**
  String get profileLogoutBody;

  /// No description provided for @profilePasswordCurrent.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi saat ini'**
  String get profilePasswordCurrent;

  /// No description provided for @profilePasswordNew.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi baru'**
  String get profilePasswordNew;

  /// No description provided for @profilePasswordConfirm.
  ///
  /// In id, this message translates to:
  /// **'Ulangi kata sandi baru'**
  String get profilePasswordConfirm;

  /// No description provided for @profilePasswordSubmit.
  ///
  /// In id, this message translates to:
  /// **'Simpan kata sandi'**
  String get profilePasswordSubmit;

  /// No description provided for @profileEyebrow.
  ///
  /// In id, this message translates to:
  /// **'PROFIL'**
  String get profileEyebrow;

  /// No description provided for @profileHeadline.
  ///
  /// In id, this message translates to:
  /// **'Atur trip sesuai gayamu'**
  String get profileHeadline;

  /// No description provided for @profilePasswordGoogleOnly.
  ///
  /// In id, this message translates to:
  /// **'Akunmu dibuat lewat Google, jadi belum punya kata sandi. Buat kata sandi di sini supaya bisa masuk juga dengan email.'**
  String get profilePasswordGoogleOnly;

  /// No description provided for @swapTitle.
  ///
  /// In id, this message translates to:
  /// **'Ganti Tempat'**
  String get swapTitle;

  /// No description provided for @swapRainSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Hari ini diprediksi hujan. Tempat dalam ruangan untuk mengganti {name} ada di atas.'**
  String swapRainSubtitle(String name);

  /// No description provided for @swapTabRecommended.
  ///
  /// In id, this message translates to:
  /// **'Rekomendasi'**
  String get swapTabRecommended;

  /// No description provided for @swapTabSearch.
  ///
  /// In id, this message translates to:
  /// **'Cari Manual'**
  String get swapTabSearch;

  /// No description provided for @swapSearchHint.
  ///
  /// In id, this message translates to:
  /// **'Cari nama tempat'**
  String get swapSearchHint;

  /// No description provided for @swapEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada tempat pengganti yang cocok.'**
  String get swapEmpty;

  /// No description provided for @swapIndoor.
  ///
  /// In id, this message translates to:
  /// **'Dalam ruangan'**
  String get swapIndoor;

  /// No description provided for @swapOutdoor.
  ///
  /// In id, this message translates to:
  /// **'Luar ruangan'**
  String get swapOutdoor;

  /// No description provided for @placeSheetTooltip.
  ///
  /// In id, this message translates to:
  /// **'Detail tempat'**
  String get placeSheetTooltip;

  /// No description provided for @placeSheetCustomPin.
  ///
  /// In id, this message translates to:
  /// **'Pin yang kamu pasang sendiri di peta.'**
  String get placeSheetCustomPin;

  /// No description provided for @swapCurrentBadge.
  ///
  /// In id, this message translates to:
  /// **'Tempat yang diganti'**
  String get swapCurrentBadge;

  /// No description provided for @swapDaySubtitle.
  ///
  /// In id, this message translates to:
  /// **'Jadwal Hari {day}'**
  String swapDaySubtitle(int day);

  /// No description provided for @swapFilterNear.
  ///
  /// In id, this message translates to:
  /// **'Dekat (< 3 km)'**
  String get swapFilterNear;

  /// No description provided for @swapFilterRating.
  ///
  /// In id, this message translates to:
  /// **'Rating 4.5+'**
  String get swapFilterRating;

  /// No description provided for @swapFilterCheap.
  ///
  /// In id, this message translates to:
  /// **'Hemat (≤ Rp50rb)'**
  String get swapFilterCheap;

  /// No description provided for @swapEngineTitle.
  ///
  /// In id, this message translates to:
  /// **'Pengganti Cerdas'**
  String get swapEngineTitle;

  /// No description provided for @swapEngineBody.
  ///
  /// In id, this message translates to:
  /// **'Diurutkan dari minat, jarak, anggaran dan rating trip-mu. Tempat yang tutup di hari ini tidak ikut.'**
  String get swapEngineBody;

  /// No description provided for @swapBestTitle.
  ///
  /// In id, this message translates to:
  /// **'Pilihan Alternatif Terbaik'**
  String get swapBestTitle;

  /// No description provided for @swapSortedBy.
  ///
  /// In id, this message translates to:
  /// **'Diurutkan: Paling Pas'**
  String get swapSortedBy;

  /// No description provided for @swapSearchResults.
  ///
  /// In id, this message translates to:
  /// **'Hasil Pencarian'**
  String get swapSearchResults;

  /// No description provided for @swapMatch.
  ///
  /// In id, this message translates to:
  /// **'Cocok {percent}%'**
  String swapMatch(int percent);

  /// No description provided for @swapTopPick.
  ///
  /// In id, this message translates to:
  /// **'Rekomendasi Utama'**
  String get swapTopPick;

  /// No description provided for @swapAlreadyInTrip.
  ///
  /// In id, this message translates to:
  /// **'Sudah ada di trip ini'**
  String get swapAlreadyInTrip;

  /// No description provided for @swapRainNoIndoor.
  ///
  /// In id, this message translates to:
  /// **'Hari ini diprediksi hujan, tetapi belum ada tempat dalam ruangan yang cocok untuk mengganti {name}.'**
  String swapRainNoIndoor(String name);

  /// No description provided for @swapSummaryLabel.
  ///
  /// In id, this message translates to:
  /// **'Ganti:'**
  String get swapSummaryLabel;

  /// No description provided for @swapPickHint.
  ///
  /// In id, this message translates to:
  /// **'Pilih tempat pengganti di atas'**
  String get swapPickHint;

  /// No description provided for @swapApply.
  ///
  /// In id, this message translates to:
  /// **'Terapkan Penggantian'**
  String get swapApply;

  /// No description provided for @swapNoFilterResults.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada tempat yang cocok dengan filter ini.'**
  String get swapNoFilterResults;

  /// No description provided for @stopSheetDetail.
  ///
  /// In id, this message translates to:
  /// **'Detail Tempat Wisata'**
  String get stopSheetDetail;

  /// No description provided for @stopSheetDetailHint.
  ///
  /// In id, this message translates to:
  /// **'Lihat deskripsi, fasilitas, tiket & ulasan'**
  String get stopSheetDetailHint;

  /// No description provided for @stopSheetSwap.
  ///
  /// In id, this message translates to:
  /// **'Ganti Lokasi Wisata'**
  String get stopSheetSwap;

  /// No description provided for @stopSheetSwapHint.
  ///
  /// In id, this message translates to:
  /// **'Cari alternatif tempat wisata lain untuk jadwal ini'**
  String get stopSheetSwapHint;

  /// No description provided for @stopSheetMaps.
  ///
  /// In id, this message translates to:
  /// **'Buka di Google Maps'**
  String get stopSheetMaps;

  /// No description provided for @stopSheetMapsHint.
  ///
  /// In id, this message translates to:
  /// **'Petunjuk arah navigasi rute ke lokasi'**
  String get stopSheetMapsHint;

  /// No description provided for @stopSheetFromYou.
  ///
  /// In id, this message translates to:
  /// **'± {km} km dari lokasimu'**
  String stopSheetFromYou(String km);

  /// No description provided for @swapSlot.
  ///
  /// In id, this message translates to:
  /// **'Tempat ke-{order} hari ini'**
  String swapSlot(int order);

  /// No description provided for @swapDriveMinutes.
  ///
  /// In id, this message translates to:
  /// **'±{minutes} mnt berkendara'**
  String swapDriveMinutes(int minutes);

  /// No description provided for @swapRouteShorter.
  ///
  /// In id, this message translates to:
  /// **'Rute hari ini lebih hemat ±{km} km (±{minutes} mnt).'**
  String swapRouteShorter(String km, int minutes);

  /// No description provided for @swapRouteLonger.
  ///
  /// In id, this message translates to:
  /// **'Rute hari ini bertambah ±{km} km (±{minutes} mnt).'**
  String swapRouteLonger(String km, int minutes);

  /// No description provided for @swapRouteSame.
  ///
  /// In id, this message translates to:
  /// **'Searah dengan rute hari ini, jarak tempuh hampir sama.'**
  String get swapRouteSame;

  /// No description provided for @swapDeltaSave.
  ///
  /// In id, this message translates to:
  /// **'Hemat {km} km'**
  String swapDeltaSave(String km);

  /// No description provided for @swapDeltaExtra.
  ///
  /// In id, this message translates to:
  /// **'+{km} km'**
  String swapDeltaExtra(String km);

  /// No description provided for @swapDeltaSame.
  ///
  /// In id, this message translates to:
  /// **'≈ sama'**
  String get swapDeltaSame;

  /// No description provided for @swapDurationHours.
  ///
  /// In id, this message translates to:
  /// **'{hours} jam'**
  String swapDurationHours(int hours);

  /// No description provided for @swapDurationHoursMinutes.
  ///
  /// In id, this message translates to:
  /// **'{hours}j {minutes}m'**
  String swapDurationHoursMinutes(int hours, int minutes);

  /// No description provided for @swapBusyTitle.
  ///
  /// In id, this message translates to:
  /// **'Mengganti tempat'**
  String get swapBusyTitle;

  /// No description provided for @swapBusyMessage.
  ///
  /// In id, this message translates to:
  /// **'{name} masuk ke jadwal Hari {day} dan rutenya disusun ulang. Tunggu sebentar ya.'**
  String swapBusyMessage(String name, int day);

  /// No description provided for @swapDone.
  ///
  /// In id, this message translates to:
  /// **'Diganti dengan {name}.'**
  String swapDone(String name);

  /// No description provided for @weatherClear.
  ///
  /// In id, this message translates to:
  /// **'Cerah'**
  String get weatherClear;

  /// No description provided for @weatherCloudy.
  ///
  /// In id, this message translates to:
  /// **'Berawan'**
  String get weatherCloudy;

  /// No description provided for @weatherFog.
  ///
  /// In id, this message translates to:
  /// **'Berkabut'**
  String get weatherFog;

  /// No description provided for @weatherRain.
  ///
  /// In id, this message translates to:
  /// **'Hujan'**
  String get weatherRain;

  /// No description provided for @weatherThunderstorm.
  ///
  /// In id, this message translates to:
  /// **'Hujan petir'**
  String get weatherThunderstorm;

  /// No description provided for @weatherSummary.
  ///
  /// In id, this message translates to:
  /// **'{min}-{max}°C · peluang hujan {chance}%'**
  String weatherSummary(int min, int max, int chance);

  /// No description provided for @weatherRainWarning.
  ///
  /// In id, this message translates to:
  /// **'Diprediksi hujan, ada {count} tempat luar ruangan hari ini. Pertimbangkan menggantinya dengan tempat dalam ruangan.'**
  String weatherRainWarning(int count);

  /// No description provided for @weatherRainBadge.
  ///
  /// In id, this message translates to:
  /// **'Hujan, ganti?'**
  String get weatherRainBadge;

  /// No description provided for @weatherReminderTitle.
  ///
  /// In id, this message translates to:
  /// **'Cek cuaca untuk {title}'**
  String weatherReminderTitle(String title);

  /// No description provided for @weatherReminderBody.
  ///
  /// In id, this message translates to:
  /// **'Trip kamu tinggal 7 hari lagi. Prakiraan cuaca sudah bisa dilihat di itinerary.'**
  String get weatherReminderBody;

  /// No description provided for @weatherReminderChannel.
  ///
  /// In id, this message translates to:
  /// **'Pengingat cuaca'**
  String get weatherReminderChannel;

  /// No description provided for @weatherReminderChannelDescription.
  ///
  /// In id, this message translates to:
  /// **'Pengingat cek prakiraan cuaca menjelang trip'**
  String get weatherReminderChannelDescription;

  /// No description provided for @dayReminderTitle.
  ///
  /// In id, this message translates to:
  /// **'{title}: hari ke-{day}'**
  String dayReminderTitle(String title, int day);

  /// No description provided for @dayReminderBody.
  ///
  /// In id, this message translates to:
  /// **'{count} tempat menunggu hari ini, mulai dari {first} pukul {time}.'**
  String dayReminderBody(int count, String first, String time);

  /// No description provided for @dayReminderChannel.
  ///
  /// In id, this message translates to:
  /// **'Pengingat hari trip'**
  String get dayReminderChannel;

  /// No description provided for @dayReminderChannelDescription.
  ///
  /// In id, this message translates to:
  /// **'Pengingat di awal setiap hari trip'**
  String get dayReminderChannelDescription;

  /// No description provided for @tripPaceRelaxed.
  ///
  /// In id, this message translates to:
  /// **'Santai'**
  String get tripPaceRelaxed;

  /// No description provided for @tripPaceStandard.
  ///
  /// In id, this message translates to:
  /// **'Standar'**
  String get tripPaceStandard;

  /// No description provided for @tripPacePacked.
  ///
  /// In id, this message translates to:
  /// **'Padat'**
  String get tripPacePacked;

  /// No description provided for @tripSummaryBudget.
  ///
  /// In id, this message translates to:
  /// **'Anggaran'**
  String get tripSummaryBudget;

  /// No description provided for @tripSummaryDuration.
  ///
  /// In id, this message translates to:
  /// **'Durasi'**
  String get tripSummaryDuration;

  /// No description provided for @tripSummaryHours.
  ///
  /// In id, this message translates to:
  /// **'Jam harian'**
  String get tripSummaryHours;

  /// No description provided for @liveMapDay.
  ///
  /// In id, this message translates to:
  /// **'Hari {day}'**
  String liveMapDay(int day);

  /// No description provided for @liveMapProgress.
  ///
  /// In id, this message translates to:
  /// **'{visited} dari {total} tempat dikunjungi'**
  String liveMapProgress(int visited, int total);

  /// No description provided for @liveMapStop.
  ///
  /// In id, this message translates to:
  /// **'Hentikan'**
  String get liveMapStop;

  /// No description provided for @liveMapDayDoneTitle.
  ///
  /// In id, this message translates to:
  /// **'Perjalanan hari ini selesai!'**
  String get liveMapDayDoneTitle;

  /// No description provided for @liveMapDayDoneBody.
  ///
  /// In id, this message translates to:
  /// **'{total} tempat di Hari {day} sudah kamu kunjungi.'**
  String liveMapDayDoneBody(int total, int day);

  /// No description provided for @liveMapDayDoneNext.
  ///
  /// In id, this message translates to:
  /// **'Lihat Hari {day}'**
  String liveMapDayDoneNext(int day);

  /// No description provided for @liveMapDayDoneTrips.
  ///
  /// In id, this message translates to:
  /// **'Kembali ke Trip Saya'**
  String get liveMapDayDoneTrips;

  /// No description provided for @dayPointPinOnMap.
  ///
  /// In id, this message translates to:
  /// **'Pin di peta'**
  String get dayPointPinOnMap;

  /// No description provided for @dayPointPinOnMapHint.
  ///
  /// In id, this message translates to:
  /// **'Untuk penginapan yang tidak ada di katalog'**
  String get dayPointPinOnMapHint;

  /// No description provided for @dayPointSearchTitle.
  ///
  /// In id, this message translates to:
  /// **'Atau cari hotel'**
  String get dayPointSearchTitle;

  /// No description provided for @dayPointMainHotel.
  ///
  /// In id, this message translates to:
  /// **'Hotel utama'**
  String get dayPointMainHotel;

  /// No description provided for @dayPointMainHotelCaption.
  ///
  /// In id, this message translates to:
  /// **'Sama seperti hari lainnya: {name}'**
  String dayPointMainHotelCaption(String name);

  /// No description provided for @dayPointSameAsStart.
  ///
  /// In id, this message translates to:
  /// **'Sama dengan titik awal'**
  String get dayPointSameAsStart;

  /// No description provided for @dayPointSameAsStartCaption.
  ///
  /// In id, this message translates to:
  /// **'Hari ini pulang ke tempat berangkat'**
  String get dayPointSameAsStartCaption;

  /// No description provided for @dayPointStartTitle.
  ///
  /// In id, this message translates to:
  /// **'Titik awal Hari {day}'**
  String dayPointStartTitle(int day);

  /// No description provided for @dayPointEndTitle.
  ///
  /// In id, this message translates to:
  /// **'Titik akhir Hari {day}'**
  String dayPointEndTitle(int day);

  /// No description provided for @dayPointStart.
  ///
  /// In id, this message translates to:
  /// **'Mulai'**
  String get dayPointStart;

  /// No description provided for @dayPointEnd.
  ///
  /// In id, this message translates to:
  /// **'Selesai'**
  String get dayPointEnd;

  /// No description provided for @dayPointChange.
  ///
  /// In id, this message translates to:
  /// **'Ganti'**
  String get dayPointChange;

  /// No description provided for @dayPointEndAt.
  ///
  /// In id, this message translates to:
  /// **'Selesai di {name}'**
  String dayPointEndAt(String name);

  /// No description provided for @dayPointBusyTitle.
  ///
  /// In id, this message translates to:
  /// **'Menghitung ulang rute'**
  String get dayPointBusyTitle;

  /// No description provided for @dayPointBusyStart.
  ///
  /// In id, this message translates to:
  /// **'Menyimpan titik awal Hari {day} dan menyusun ulang rutenya. Tunggu sebentar ya.'**
  String dayPointBusyStart(int day);

  /// No description provided for @dayPointBusyEnd.
  ///
  /// In id, this message translates to:
  /// **'Menyimpan titik akhir Hari {day} dan menyusun ulang rutenya. Tunggu sebentar ya.'**
  String dayPointBusyEnd(int day);

  /// No description provided for @tripHotelBusyTitle.
  ///
  /// In id, this message translates to:
  /// **'Menyimpan titik perjalanan'**
  String get tripHotelBusyTitle;

  /// No description provided for @tripHotelBusySimple.
  ///
  /// In id, this message translates to:
  /// **'Hotel disimpan sebagai titik awal dan akhir setiap hari. Tunggu sebentar ya.'**
  String get tripHotelBusySimple;

  /// No description provided for @tripHotelBusyDetail.
  ///
  /// In id, this message translates to:
  /// **'Hotel dan titik awal/akhir tiap hari disimpan, rute tiap hari ikut disiapkan. Tunggu sebentar ya.'**
  String get tripHotelBusyDetail;

  /// No description provided for @dayPointSaved.
  ///
  /// In id, this message translates to:
  /// **'Titik Hari {day} disimpan, rutenya dihitung ulang.'**
  String dayPointSaved(int day);

  /// No description provided for @tripHotelModeSimple.
  ///
  /// In id, this message translates to:
  /// **'Simpel'**
  String get tripHotelModeSimple;

  /// No description provided for @tripHotelModeDetail.
  ///
  /// In id, this message translates to:
  /// **'Detail'**
  String get tripHotelModeDetail;

  /// No description provided for @tripHotelModeSimpleHint.
  ///
  /// In id, this message translates to:
  /// **'Satu hotel untuk semua hari: berangkat dan pulang ke hotel yang sama.'**
  String get tripHotelModeSimpleHint;

  /// No description provided for @tripHotelModeDetailHint.
  ///
  /// In id, this message translates to:
  /// **'Pindah hotel di tengah trip? Atur titik mulai dan selesai tiap hari di bawah.'**
  String get tripHotelModeDetailHint;

  /// No description provided for @tripHotelMainLabel.
  ///
  /// In id, this message translates to:
  /// **'Hotel utama'**
  String get tripHotelMainLabel;

  /// No description provided for @tripHotelPerDayTitle.
  ///
  /// In id, this message translates to:
  /// **'Titik mulai & selesai per hari'**
  String get tripHotelPerDayTitle;

  /// No description provided for @tripHotelPerDayHint.
  ///
  /// In id, this message translates to:
  /// **'Defaultnya hotel utama. Ganti hari yang berbeda saja.'**
  String get tripHotelPerDayHint;

  /// No description provided for @tripHotelPickMainFirst.
  ///
  /// In id, this message translates to:
  /// **'Pilih hotel utama dulu'**
  String get tripHotelPickMainFirst;

  /// No description provided for @wishlistEyebrow.
  ///
  /// In id, this message translates to:
  /// **'KOLEKSIMU'**
  String get wishlistEyebrow;

  /// No description provided for @wishlistTitle.
  ///
  /// In id, this message translates to:
  /// **'Wishlist Saya'**
  String get wishlistTitle;

  /// No description provided for @wishlistSearchHint.
  ///
  /// In id, this message translates to:
  /// **'Cari di wishlist'**
  String get wishlistSearchHint;

  /// No description provided for @wishlistSavedCount.
  ///
  /// In id, this message translates to:
  /// **'{count} tempat tersimpan'**
  String wishlistSavedCount(int count);

  /// No description provided for @wishlistSortTitle.
  ///
  /// In id, this message translates to:
  /// **'Urutkan'**
  String get wishlistSortTitle;

  /// No description provided for @wishlistSortNewest.
  ///
  /// In id, this message translates to:
  /// **'Baru disimpan'**
  String get wishlistSortNewest;

  /// No description provided for @wishlistSortRating.
  ///
  /// In id, this message translates to:
  /// **'Rating tertinggi'**
  String get wishlistSortRating;

  /// No description provided for @wishlistSortName.
  ///
  /// In id, this message translates to:
  /// **'Nama (A-Z)'**
  String get wishlistSortName;

  /// No description provided for @wishlistSortCost.
  ///
  /// In id, this message translates to:
  /// **'Biaya terendah'**
  String get wishlistSortCost;

  /// No description provided for @wishlistSelect.
  ///
  /// In id, this message translates to:
  /// **'Pilih banyak'**
  String get wishlistSelect;

  /// No description provided for @wishlistSelectDone.
  ///
  /// In id, this message translates to:
  /// **'Selesai'**
  String get wishlistSelectDone;

  /// No description provided for @wishlistSelectedCount.
  ///
  /// In id, this message translates to:
  /// **'{count} dipilih'**
  String wishlistSelectedCount(int count);

  /// No description provided for @wishlistSelectHint.
  ///
  /// In id, this message translates to:
  /// **'Pilih tempat untuk dihapus atau dimasukkan ke trip'**
  String get wishlistSelectHint;

  /// No description provided for @wishlistRemove.
  ///
  /// In id, this message translates to:
  /// **'Hapus'**
  String get wishlistRemove;

  /// No description provided for @wishlistRemoved.
  ///
  /// In id, this message translates to:
  /// **'{name} dihapus dari wishlist.'**
  String wishlistRemoved(String name);

  /// No description provided for @wishlistUndo.
  ///
  /// In id, this message translates to:
  /// **'Batalkan'**
  String get wishlistUndo;

  /// No description provided for @wishlistRemovedMany.
  ///
  /// In id, this message translates to:
  /// **'{count} tempat dihapus dari wishlist.'**
  String wishlistRemovedMany(int count);

  /// No description provided for @wishlistRemoveFailed.
  ///
  /// In id, this message translates to:
  /// **'{count} tempat gagal dihapus. Coba lagi.'**
  String wishlistRemoveFailed(int count);

  /// No description provided for @wishlistAddedMany.
  ///
  /// In id, this message translates to:
  /// **'{count} tempat ditambahkan ke wishlist {title}.'**
  String wishlistAddedMany(int count, String title);

  /// No description provided for @wishlistAddFailed.
  ///
  /// In id, this message translates to:
  /// **'{count} tempat gagal ditambahkan.'**
  String wishlistAddFailed(int count);

  /// No description provided for @wishlistGuestTitle.
  ///
  /// In id, this message translates to:
  /// **'Masuk untuk melihat wishlist'**
  String get wishlistGuestTitle;

  /// No description provided for @wishlistGuestBody.
  ///
  /// In id, this message translates to:
  /// **'Tempat yang kamu simpan dengan ikon hati akan terkumpul di sini.'**
  String get wishlistGuestBody;

  /// No description provided for @wishlistEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Wishlist masih kosong'**
  String get wishlistEmptyTitle;

  /// No description provided for @wishlistEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Tekan ikon hati pada tempat di katalog untuk menyimpannya ke sini.'**
  String get wishlistEmptyBody;

  /// No description provided for @wishlistExplore.
  ///
  /// In id, this message translates to:
  /// **'Jelajahi katalog'**
  String get wishlistExplore;

  /// No description provided for @wishlistClearFilters.
  ///
  /// In id, this message translates to:
  /// **'Hapus filter'**
  String get wishlistClearFilters;

  /// No description provided for @wishlistLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Wishlist gagal dimuat. Coba lagi.'**
  String get wishlistLoadFailed;

  /// No description provided for @forgotTitle.
  ///
  /// In id, this message translates to:
  /// **'Lupa Kata Sandi'**
  String get forgotTitle;

  /// No description provided for @forgotSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Masukkan email akunmu. Kami kirim tautan untuk membuat kata sandi baru.'**
  String get forgotSubtitle;

  /// No description provided for @forgotSubmit.
  ///
  /// In id, this message translates to:
  /// **'Kirim Tautan'**
  String get forgotSubmit;

  /// No description provided for @forgotSentTitle.
  ///
  /// In id, this message translates to:
  /// **'Cek email kamu'**
  String get forgotSentTitle;

  /// No description provided for @forgotSentFallback.
  ///
  /// In id, this message translates to:
  /// **'Jika email terdaftar, tautan atur ulang kata sandi telah dikirim.'**
  String get forgotSentFallback;

  /// No description provided for @forgotSentHint.
  ///
  /// In id, this message translates to:
  /// **'Buka tautan di email itu, buat kata sandi baru, lalu kembali ke sini untuk masuk. Tautan berlaku 60 menit.'**
  String get forgotSentHint;

  /// No description provided for @forgotRemembered.
  ///
  /// In id, this message translates to:
  /// **'Ingat kata sandimu?'**
  String get forgotRemembered;

  /// No description provided for @onboardingTitle.
  ///
  /// In id, this message translates to:
  /// **'Pilih minat wisatamu'**
  String get onboardingTitle;

  /// No description provided for @onboardingGreeting.
  ///
  /// In id, this message translates to:
  /// **'Hai {name}, apa yang kamu suka?'**
  String onboardingGreeting(String name);

  /// No description provided for @onboardingSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Pilih minimal satu minat. Rekomendasi tempat dan itinerary akan menyesuaikan pilihanmu.'**
  String get onboardingSubtitle;

  /// No description provided for @onboardingPickHint.
  ///
  /// In id, this message translates to:
  /// **'Pilih minimal satu minat untuk lanjut'**
  String get onboardingPickHint;

  /// No description provided for @onboardingSelectedCount.
  ///
  /// In id, this message translates to:
  /// **'{count} minat dipilih. Bisa diubah kapan saja di Profil.'**
  String onboardingSelectedCount(int count);

  /// No description provided for @onboardingContinue.
  ///
  /// In id, this message translates to:
  /// **'Selesai & Mulai Jelajahi'**
  String get onboardingContinue;

  /// No description provided for @onboardingStep.
  ///
  /// In id, this message translates to:
  /// **'LANGKAH {step} DARI 2'**
  String onboardingStep(int step);

  /// No description provided for @onboardingNext.
  ///
  /// In id, this message translates to:
  /// **'Lanjut'**
  String get onboardingNext;

  /// No description provided for @onboardingBack.
  ///
  /// In id, this message translates to:
  /// **'Kembali'**
  String get onboardingBack;

  /// No description provided for @onboardingPriorityTitle.
  ///
  /// In id, this message translates to:
  /// **'Atur prioritasmu'**
  String get onboardingPriorityTitle;

  /// No description provided for @onboardingPrioritySubtitle.
  ///
  /// In id, this message translates to:
  /// **'Geser 0 (tidak penting) sampai 10 (paling penting). Sistem memakai nilai ini untuk menghitung rekomendasi tempat dan rute itinerary-mu.'**
  String get onboardingPrioritySubtitle;

  /// No description provided for @onboardingPriorityHint.
  ///
  /// In id, this message translates to:
  /// **'Nilai awal 5 berarti semua faktor sama penting. Bisa diubah kapan saja di Profil.'**
  String get onboardingPriorityHint;

  /// No description provided for @detailWishlistSaved.
  ///
  /// In id, this message translates to:
  /// **'Tersimpan di wishlist'**
  String get detailWishlistSaved;

  /// No description provided for @detailWishlistRemoved.
  ///
  /// In id, this message translates to:
  /// **'Dihapus dari wishlist'**
  String get detailWishlistRemoved;

  /// No description provided for @detailWishlistView.
  ///
  /// In id, this message translates to:
  /// **'Lihat'**
  String get detailWishlistView;

  /// No description provided for @savedTripsEyebrow.
  ///
  /// In id, this message translates to:
  /// **'PERJALANANMU'**
  String get savedTripsEyebrow;

  /// No description provided for @savedTripsTitle.
  ///
  /// In id, this message translates to:
  /// **'Trip Tersimpan'**
  String get savedTripsTitle;

  /// No description provided for @savedTripsShared.
  ///
  /// In id, this message translates to:
  /// **'Dibagikan'**
  String get savedTripsShared;

  /// No description provided for @savedTripsEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada trip {status}'**
  String savedTripsEmptyTitle(String status);

  /// No description provided for @savedTripsEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Trip pertamamu tinggal 1 tap lagi!'**
  String get savedTripsEmptyBody;

  /// No description provided for @savedTripsEmptyOtherBody.
  ///
  /// In id, this message translates to:
  /// **'Trip dengan status ini akan tampil di sini.'**
  String get savedTripsEmptyOtherBody;

  /// No description provided for @savedTripsTabSemantics.
  ///
  /// In id, this message translates to:
  /// **'{label}, {count} trip'**
  String savedTripsTabSemantics(String label, int count);

  /// No description provided for @tripStatusOngoing.
  ///
  /// In id, this message translates to:
  /// **'Berlangsung'**
  String get tripStatusOngoing;

  /// No description provided for @tripStatusUpcoming.
  ///
  /// In id, this message translates to:
  /// **'Akan Datang'**
  String get tripStatusUpcoming;

  /// No description provided for @tripStatusDone.
  ///
  /// In id, this message translates to:
  /// **'Selesai'**
  String get tripStatusDone;

  /// No description provided for @tripStatusDraft.
  ///
  /// In id, this message translates to:
  /// **'Draft'**
  String get tripStatusDraft;

  /// No description provided for @tripMenuManage.
  ///
  /// In id, this message translates to:
  /// **'Kelola trip'**
  String get tripMenuManage;

  /// No description provided for @tripMenuExport.
  ///
  /// In id, this message translates to:
  /// **'Ekspor PDF'**
  String get tripMenuExport;

  /// No description provided for @tripMenuInvite.
  ///
  /// In id, this message translates to:
  /// **'Undang ke Itinerary'**
  String get tripMenuInvite;

  /// No description provided for @tripMenuEdit.
  ///
  /// In id, this message translates to:
  /// **'Ubah Trip'**
  String get tripMenuEdit;

  /// No description provided for @tripMenuRegenerate.
  ///
  /// In id, this message translates to:
  /// **'Buat Ulang Itinerary'**
  String get tripMenuRegenerate;

  /// No description provided for @tripMenuDelete.
  ///
  /// In id, this message translates to:
  /// **'Hapus Trip'**
  String get tripMenuDelete;

  /// No description provided for @tripCardDayOf.
  ///
  /// In id, this message translates to:
  /// **'Hari {day}/{total}'**
  String tripCardDayOf(int day, int total);

  /// No description provided for @tripCardUnscheduled.
  ///
  /// In id, this message translates to:
  /// **'Belum dijadwalkan'**
  String get tripCardUnscheduled;

  /// No description provided for @tripCardDays.
  ///
  /// In id, this message translates to:
  /// **'{count} hari'**
  String tripCardDays(int count);

  /// No description provided for @tripCardLive.
  ///
  /// In id, this message translates to:
  /// **'Sedang berjalan'**
  String get tripCardLive;

  /// No description provided for @tripCardWishlistCount.
  ///
  /// In id, this message translates to:
  /// **'{count} di wishlist'**
  String tripCardWishlistCount(int count);

  /// No description provided for @tripCardPlaces.
  ///
  /// In id, this message translates to:
  /// **'{count} tempat'**
  String tripCardPlaces(int count);

  /// No description provided for @tripCardNoDates.
  ///
  /// In id, this message translates to:
  /// **'Tanggal belum diatur'**
  String get tripCardNoDates;

  /// No description provided for @tripCardProgress.
  ///
  /// In id, this message translates to:
  /// **'Progres kunjungan'**
  String get tripCardProgress;

  /// No description provided for @tripCardVisited.
  ///
  /// In id, this message translates to:
  /// **'{visited}/{total} tempat'**
  String tripCardVisited(int visited, int total);

  /// No description provided for @tripCardSpent.
  ///
  /// In id, this message translates to:
  /// **'Terpakai'**
  String get tripCardSpent;

  /// No description provided for @tripCardBudget.
  ///
  /// In id, this message translates to:
  /// **'Anggaran'**
  String get tripCardBudget;

  /// No description provided for @tripCardOpenLiveMap.
  ///
  /// In id, this message translates to:
  /// **'Lihat Live Map'**
  String get tripCardOpenLiveMap;

  /// No description provided for @tripCardSeeDetail.
  ///
  /// In id, this message translates to:
  /// **'Lihat detail'**
  String get tripCardSeeDetail;

  /// No description provided for @tripCardReview.
  ///
  /// In id, this message translates to:
  /// **'Beri ulasan'**
  String get tripCardReview;

  /// No description provided for @tripCardNextStep.
  ///
  /// In id, this message translates to:
  /// **'Langkah berikutnya'**
  String get tripCardNextStep;

  /// No description provided for @tripCardSetPreferences.
  ///
  /// In id, this message translates to:
  /// **'Atur preferensi'**
  String get tripCardSetPreferences;

  /// No description provided for @tripCardContinue.
  ///
  /// In id, this message translates to:
  /// **'Lanjutkan'**
  String get tripCardContinue;

  /// No description provided for @sharedTripsLinkRequired.
  ///
  /// In id, this message translates to:
  /// **'Tempel tautan undangan dari pemilik trip.'**
  String get sharedTripsLinkRequired;

  /// No description provided for @sharedTripsLinkInvalid.
  ///
  /// In id, this message translates to:
  /// **'Tautan undangan tidak valid atau sudah dimatikan pemilik trip.'**
  String get sharedTripsLinkInvalid;

  /// No description provided for @sharedTripsEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada trip yang dibagikan kepadamu.'**
  String get sharedTripsEmpty;

  /// No description provided for @sharedTripsHaveLink.
  ///
  /// In id, this message translates to:
  /// **'Punya tautan undangan?'**
  String get sharedTripsHaveLink;

  /// No description provided for @sharedTripsLinkHint.
  ///
  /// In id, this message translates to:
  /// **'Tempel tautan di sini'**
  String get sharedTripsLinkHint;

  /// No description provided for @sharedTripsJoin.
  ///
  /// In id, this message translates to:
  /// **'Gabung'**
  String get sharedTripsJoin;

  /// No description provided for @sharedTripsFrom.
  ///
  /// In id, this message translates to:
  /// **'Dari {owner}'**
  String sharedTripsFrom(String owner);

  /// No description provided for @sharedTripsNoItinerary.
  ///
  /// In id, this message translates to:
  /// **'Itinerary belum dibuat'**
  String get sharedTripsNoItinerary;

  /// No description provided for @inviteTitle.
  ///
  /// In id, this message translates to:
  /// **'Undang ke Itinerary'**
  String get inviteTitle;

  /// No description provided for @inviteSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Viewer hanya dapat melihat trip ini, tidak dapat mengubahnya.'**
  String get inviteSubtitle;

  /// No description provided for @inviteEmailHint.
  ///
  /// In id, this message translates to:
  /// **'Email pengguna SmartTrip'**
  String get inviteEmailHint;

  /// No description provided for @inviteEmailInvalid.
  ///
  /// In id, this message translates to:
  /// **'Masukkan email yang valid.'**
  String get inviteEmailInvalid;

  /// No description provided for @inviteSend.
  ///
  /// In id, this message translates to:
  /// **'Kirim Undangan'**
  String get inviteSend;

  /// No description provided for @inviteSent.
  ///
  /// In id, this message translates to:
  /// **'Undangan dikirim ke {email} jika terdaftar di SmartTrip. Ia menjadi viewer setelah membuka tautannya.'**
  String inviteSent(String email);

  /// No description provided for @inviteLinkTitle.
  ///
  /// In id, this message translates to:
  /// **'Tautan undangan'**
  String get inviteLinkTitle;

  /// No description provided for @inviteLinkHint.
  ///
  /// In id, this message translates to:
  /// **'Penerima perlu login, lalu otomatis menjadi viewer.'**
  String get inviteLinkHint;

  /// No description provided for @inviteLinkCreate.
  ///
  /// In id, this message translates to:
  /// **'Buat tautan undangan'**
  String get inviteLinkCreate;

  /// No description provided for @inviteLinkDisable.
  ///
  /// In id, this message translates to:
  /// **'Matikan tautan'**
  String get inviteLinkDisable;

  /// No description provided for @inviteLinkDisabled.
  ///
  /// In id, this message translates to:
  /// **'Tautan undangan dimatikan. Viewer yang sudah bergabung tetap punya akses.'**
  String get inviteLinkDisabled;

  /// No description provided for @inviteLinkCopy.
  ///
  /// In id, this message translates to:
  /// **'Salin tautan'**
  String get inviteLinkCopy;

  /// No description provided for @inviteLinkCopied.
  ///
  /// In id, this message translates to:
  /// **'Tautan undangan disalin'**
  String get inviteLinkCopied;

  /// No description provided for @inviteViewersTitle.
  ///
  /// In id, this message translates to:
  /// **'Yang dapat melihat'**
  String get inviteViewersTitle;

  /// No description provided for @inviteViewersEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada viewer.'**
  String get inviteViewersEmpty;

  /// No description provided for @inviteRevoke.
  ///
  /// In id, this message translates to:
  /// **'Cabut akses'**
  String get inviteRevoke;

  /// No description provided for @inviteRevokeTitle.
  ///
  /// In id, this message translates to:
  /// **'Cabut akses {name}?'**
  String inviteRevokeTitle(String name);

  /// No description provided for @inviteRevokeBody.
  ///
  /// In id, this message translates to:
  /// **'{name} tidak bisa lagi melihat itinerary ini. Kamu bisa mengundangnya lagi kapan saja.'**
  String inviteRevokeBody(String name);

  /// No description provided for @inviteRevokeConfirm.
  ///
  /// In id, this message translates to:
  /// **'Cabut Akses'**
  String get inviteRevokeConfirm;

  /// No description provided for @reviewRating5.
  ///
  /// In id, this message translates to:
  /// **'Luar biasa'**
  String get reviewRating5;

  /// No description provided for @reviewRating4.
  ///
  /// In id, this message translates to:
  /// **'Sangat puas'**
  String get reviewRating4;

  /// No description provided for @reviewRating3.
  ///
  /// In id, this message translates to:
  /// **'Cukup baik'**
  String get reviewRating3;

  /// No description provided for @reviewRating2.
  ///
  /// In id, this message translates to:
  /// **'Kurang puas'**
  String get reviewRating2;

  /// No description provided for @reviewRating1.
  ///
  /// In id, this message translates to:
  /// **'Mengecewakan'**
  String get reviewRating1;

  /// No description provided for @reviewRatingPick.
  ///
  /// In id, this message translates to:
  /// **'Pilih 1 sampai 5 bintang'**
  String get reviewRatingPick;

  /// No description provided for @reviewRatingRequired.
  ///
  /// In id, this message translates to:
  /// **'Pilih rating 1 sampai 5 bintang.'**
  String get reviewRatingRequired;

  /// No description provided for @reviewSent.
  ///
  /// In id, this message translates to:
  /// **'Ulasan terkirim. Terima kasih!'**
  String get reviewSent;

  /// No description provided for @reviewUpdated.
  ///
  /// In id, this message translates to:
  /// **'Ulasan diperbarui.'**
  String get reviewUpdated;

  /// No description provided for @reviewDeleteTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus ulasan?'**
  String get reviewDeleteTitle;

  /// No description provided for @reviewDeleteBody.
  ///
  /// In id, this message translates to:
  /// **'Ulasanmu untuk tempat ini akan dihapus dan rating tempat ikut diperbarui.'**
  String get reviewDeleteBody;

  /// No description provided for @reviewDeleted.
  ///
  /// In id, this message translates to:
  /// **'Ulasan dihapus.'**
  String get reviewDeleted;

  /// No description provided for @actionDelete.
  ///
  /// In id, this message translates to:
  /// **'Hapus'**
  String get actionDelete;

  /// No description provided for @reviewWrite.
  ///
  /// In id, this message translates to:
  /// **'Beri Ulasan'**
  String get reviewWrite;

  /// No description provided for @reviewEdit.
  ///
  /// In id, this message translates to:
  /// **'Ubah Ulasan'**
  String get reviewEdit;

  /// No description provided for @reviewEditOwn.
  ///
  /// In id, this message translates to:
  /// **'Ubah Ulasanmu'**
  String get reviewEditOwn;

  /// No description provided for @reviewQuestion.
  ///
  /// In id, this message translates to:
  /// **'Bagaimana pengalamanmu?'**
  String get reviewQuestion;

  /// No description provided for @reviewStars.
  ///
  /// In id, this message translates to:
  /// **'{count} bintang'**
  String reviewStars(int count);

  /// No description provided for @reviewComment.
  ///
  /// In id, this message translates to:
  /// **'Komentar '**
  String get reviewComment;

  /// No description provided for @reviewOptional.
  ///
  /// In id, this message translates to:
  /// **'(opsional)'**
  String get reviewOptional;

  /// No description provided for @reviewCommentHint.
  ///
  /// In id, this message translates to:
  /// **'Ceritakan pengalaman atau tips untuk wisatawan lain'**
  String get reviewCommentHint;

  /// No description provided for @reviewSubmit.
  ///
  /// In id, this message translates to:
  /// **'Kirim Ulasan'**
  String get reviewSubmit;

  /// No description provided for @actionSaveChanges.
  ///
  /// In id, this message translates to:
  /// **'Simpan Perubahan'**
  String get actionSaveChanges;

  /// No description provided for @reviewStopHint.
  ///
  /// In id, this message translates to:
  /// **'Nilai tempat ini setelah berkunjung'**
  String get reviewStopHint;

  /// No description provided for @pdfPreparing.
  ///
  /// In id, this message translates to:
  /// **'Menyiapkan PDF: peta, foto, dan cuaca...'**
  String get pdfPreparing;

  /// No description provided for @pdfFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengekspor PDF. Coba lagi.'**
  String get pdfFailed;

  /// No description provided for @regenerateTitle.
  ///
  /// In id, this message translates to:
  /// **'Buat ulang itinerary?'**
  String get regenerateTitle;

  /// No description provided for @regenerateBody.
  ///
  /// In id, this message translates to:
  /// **'Ubah tempat wajib di wishlist, lalu lanjutkan langkahnya sampai Buat Itinerary. Itinerary sekarang tetap ada sampai yang baru selesai dibuat, lalu diganti bersama tanda sudah dikunjungi.'**
  String get regenerateBody;

  /// No description provided for @actionContinue.
  ///
  /// In id, this message translates to:
  /// **'Lanjut'**
  String get actionContinue;

  /// No description provided for @itinerarySharedNotice.
  ///
  /// In id, this message translates to:
  /// **'Trip ini dibagikan kepadamu. Kamu hanya dapat melihatnya.'**
  String get itinerarySharedNotice;

  /// No description provided for @tripEditResetTitle.
  ///
  /// In id, this message translates to:
  /// **'Itinerary akan dibuat ulang'**
  String get tripEditResetTitle;

  /// No description provided for @tripEditResetBody.
  ///
  /// In id, this message translates to:
  /// **'Mengubah jumlah hari, anggaran, tanggal mulai, atau jam harian menghapus itinerary yang sekarang. Setelah disimpan, buat itinerary lagi dari halaman trip.'**
  String get tripEditResetBody;

  /// No description provided for @tripEditSaved.
  ///
  /// In id, this message translates to:
  /// **'Perubahan trip disimpan'**
  String get tripEditSaved;

  /// No description provided for @joinInvalid.
  ///
  /// In id, this message translates to:
  /// **'Tautan undangan tidak valid atau sudah dimatikan pemilik trip.'**
  String get joinInvalid;

  /// No description provided for @joinOpening.
  ///
  /// In id, this message translates to:
  /// **'Membuka undangan trip...'**
  String get joinOpening;

  /// No description provided for @joinToTrips.
  ///
  /// In id, this message translates to:
  /// **'Ke Trip Tersimpan'**
  String get joinToTrips;

  /// No description provided for @tripDeleteTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus trip?'**
  String get tripDeleteTitle;

  /// No description provided for @tripDeleteBody.
  ///
  /// In id, this message translates to:
  /// **'\"{title}\" beserta itinerary-nya akan hilang dari daftar trip. Viewer juga tidak dapat membukanya lagi.'**
  String tripDeleteBody(String title);

  /// No description provided for @tripDeleted.
  ///
  /// In id, this message translates to:
  /// **'Trip \"{title}\" dihapus'**
  String tripDeleted(String title);

  /// No description provided for @tripUntitled.
  ///
  /// In id, this message translates to:
  /// **'Trip tanpa judul'**
  String get tripUntitled;

  /// No description provided for @registerTermsBody.
  ///
  /// In id, this message translates to:
  /// **'Syarat & Ketentuan SmartTrip.'**
  String get registerTermsBody;

  /// No description provided for @registerPrivacyBody.
  ///
  /// In id, this message translates to:
  /// **'Kebijakan Privasi SmartTrip.'**
  String get registerPrivacyBody;

  /// No description provided for @pdfPage.
  ///
  /// In id, this message translates to:
  /// **'Halaman {page} dari {total}'**
  String pdfPage(int page, int total);

  /// No description provided for @pdfDailyHours.
  ///
  /// In id, this message translates to:
  /// **'jam harian {start} - {end}'**
  String pdfDailyHours(String start, String end);

  /// No description provided for @pdfStartPoint.
  ///
  /// In id, this message translates to:
  /// **'Titik awal: {name}'**
  String pdfStartPoint(String name);

  /// No description provided for @pdfStatDays.
  ///
  /// In id, this message translates to:
  /// **'hari'**
  String get pdfStatDays;

  /// No description provided for @pdfStatPlaces.
  ///
  /// In id, this message translates to:
  /// **'tempat'**
  String get pdfStatPlaces;

  /// No description provided for @pdfStatDistance.
  ///
  /// In id, this message translates to:
  /// **'jarak tempuh'**
  String get pdfStatDistance;

  /// No description provided for @pdfStatTravel.
  ///
  /// In id, this message translates to:
  /// **'di perjalanan'**
  String get pdfStatTravel;

  /// No description provided for @pdfRouteMap.
  ///
  /// In id, this message translates to:
  /// **'Peta perjalanan'**
  String get pdfRouteMap;

  /// No description provided for @pdfStartLegend.
  ///
  /// In id, this message translates to:
  /// **'A = titik awal'**
  String get pdfStartLegend;

  /// No description provided for @pdfForecast.
  ///
  /// In id, this message translates to:
  /// **'Prakiraan cuaca'**
  String get pdfForecast;

  /// No description provided for @pdfBudgetEstimate.
  ///
  /// In id, this message translates to:
  /// **'Estimasi biaya tempat {cost} dari anggaran {budget}'**
  String pdfBudgetEstimate(String cost, String budget);

  /// No description provided for @pdfBudgetOver.
  ///
  /// In id, this message translates to:
  /// **'Lebih {amount}'**
  String pdfBudgetOver(String amount);

  /// No description provided for @pdfBudgetLeft.
  ///
  /// In id, this message translates to:
  /// **'Sisa {amount}'**
  String pdfBudgetLeft(String amount);

  /// No description provided for @pdfBudgetNote.
  ///
  /// In id, this message translates to:
  /// **'Tiket dan biaya masuk tempat saja; penginapan, makan di luar daftar, dan transportasi belum termasuk.'**
  String get pdfBudgetNote;

  /// No description provided for @pdfGroupType.
  ///
  /// In id, this message translates to:
  /// **'Jenis tempat'**
  String get pdfGroupType;

  /// No description provided for @pdfGroupSource.
  ///
  /// In id, this message translates to:
  /// **'Asal pilihan'**
  String get pdfGroupSource;

  /// No description provided for @pdfYourPick.
  ///
  /// In id, this message translates to:
  /// **'Pilihanmu'**
  String get pdfYourPick;

  /// No description provided for @pdfGroupSetting.
  ///
  /// In id, this message translates to:
  /// **'Suasana'**
  String get pdfGroupSetting;

  /// No description provided for @pdfRainChance.
  ///
  /// In id, this message translates to:
  /// **'Hujan {chance}%'**
  String pdfRainChance(int chance);

  /// No description provided for @pdfDayEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada tempat pada hari ini. Buat atau lengkapi itinerary di aplikasi.'**
  String get pdfDayEmpty;

  /// No description provided for @pdfEndPin.
  ///
  /// In id, this message translates to:
  /// **'S'**
  String get pdfEndPin;

  /// No description provided for @pdfDayLegend.
  ///
  /// In id, this message translates to:
  /// **'A = titik awal {dot} S = titik selesai {dot} angka = urutan kunjungan'**
  String pdfDayLegend(String dot);

  /// No description provided for @pdfDayLegendLoop.
  ///
  /// In id, this message translates to:
  /// **'A = titik awal dan selesai {dot} angka = urutan kunjungan'**
  String pdfDayLegendLoop(String dot);

  /// No description provided for @pdfFactDistance.
  ///
  /// In id, this message translates to:
  /// **'Jarak'**
  String get pdfFactDistance;

  /// No description provided for @pdfFactTravel.
  ///
  /// In id, this message translates to:
  /// **'Di perjalanan'**
  String get pdfFactTravel;

  /// No description provided for @pdfFactAtPlaces.
  ///
  /// In id, this message translates to:
  /// **'Di tempat'**
  String get pdfFactAtPlaces;

  /// No description provided for @pdfFactCost.
  ///
  /// In id, this message translates to:
  /// **'Biaya tempat'**
  String get pdfFactCost;

  /// No description provided for @pdfFactEnds.
  ///
  /// In id, this message translates to:
  /// **'Selesai sekitar'**
  String get pdfFactEnds;

  /// No description provided for @pdfDepartFrom.
  ///
  /// In id, this message translates to:
  /// **'Berangkat dari {name}'**
  String pdfDepartFrom(String name);

  /// No description provided for @pdfLunchBreak.
  ///
  /// In id, this message translates to:
  /// **'Istirahat makan siang 1 jam, tempat bebas dipilih'**
  String get pdfLunchBreak;

  /// No description provided for @pdfArriveAt.
  ///
  /// In id, this message translates to:
  /// **'Tiba di {name}'**
  String pdfArriveAt(String name);

  /// No description provided for @pdfRainWarning.
  ///
  /// In id, this message translates to:
  /// **'Prakiraan hujan {chance}% dan ada {count} tempat outdoor. Siapkan payung, atau tukar tempat outdoor dengan tempat indoor lewat aplikasi.'**
  String pdfRainWarning(int chance, int count);

  /// No description provided for @pdfOverrunWarning.
  ///
  /// In id, this message translates to:
  /// **'Jadwal diperkirakan selesai {time}, melewati jam selesai harian {end}.'**
  String pdfOverrunWarning(String time, String end);

  /// No description provided for @pdfDashedWarning.
  ///
  /// In id, this message translates to:
  /// **'Sebagian rute digambar garis putus-putus karena rute jalannya belum ada; jarak dan waktunya perkiraan.'**
  String get pdfDashedWarning;

  /// No description provided for @pdfLunch.
  ///
  /// In id, this message translates to:
  /// **'Makan siang'**
  String get pdfLunch;

  /// No description provided for @pdfFree.
  ///
  /// In id, this message translates to:
  /// **'Gratis'**
  String get pdfFree;

  /// No description provided for @pdfCostGuess.
  ///
  /// In id, this message translates to:
  /// **'perkiraan {cost}'**
  String pdfCostGuess(String cost);

  /// No description provided for @pdfMinutesHere.
  ///
  /// In id, this message translates to:
  /// **'{minutes} mnt di sini'**
  String pdfMinutesHere(int minutes);

  /// No description provided for @pdfUntil.
  ///
  /// In id, this message translates to:
  /// **'s/d {time}'**
  String pdfUntil(String time);

  /// No description provided for @pdfFromPrevious.
  ///
  /// In id, this message translates to:
  /// **'{distance} km {dot} {duration} dari titik sebelumnya'**
  String pdfFromPrevious(String distance, String dot, String duration);

  /// No description provided for @pdfScanForRoute.
  ///
  /// In id, this message translates to:
  /// **'Pindai untuk rute'**
  String get pdfScanForRoute;

  /// No description provided for @pdfPracticalInfo.
  ///
  /// In id, this message translates to:
  /// **'Info praktis'**
  String get pdfPracticalInfo;

  /// No description provided for @pdfEmergency.
  ///
  /// In id, this message translates to:
  /// **'Nomor darurat'**
  String get pdfEmergency;

  /// No description provided for @pdfEmergencyAll.
  ///
  /// In id, this message translates to:
  /// **'Panggilan darurat (semua layanan)'**
  String get pdfEmergencyAll;

  /// No description provided for @pdfPolice.
  ///
  /// In id, this message translates to:
  /// **'Polisi'**
  String get pdfPolice;

  /// No description provided for @pdfAmbulance.
  ///
  /// In id, this message translates to:
  /// **'Ambulans'**
  String get pdfAmbulance;

  /// No description provided for @pdfFireBrigade.
  ///
  /// In id, this message translates to:
  /// **'Pemadam kebakaran'**
  String get pdfFireBrigade;

  /// No description provided for @pdfPacking.
  ///
  /// In id, this message translates to:
  /// **'Bawaan'**
  String get pdfPacking;

  /// No description provided for @pdfNotes.
  ///
  /// In id, this message translates to:
  /// **'Catatan'**
  String get pdfNotes;

  /// No description provided for @pdfFooterNote.
  ///
  /// In id, this message translates to:
  /// **'Jam dan jarak adalah perkiraan dari rute di aplikasi dengan kecepatan rata-rata 27,5 km/jam, bukan kondisi lalu lintas saat itu. Pindai QR di setiap tempat untuk membuka navigasi Google Maps. Dibuat {date} dengan SmartTrip Batam.'**
  String pdfFooterNote(String date);

  /// No description provided for @pdfPackId.
  ///
  /// In id, this message translates to:
  /// **'KTP atau identitas lain'**
  String get pdfPackId;

  /// No description provided for @pdfPackPhone.
  ///
  /// In id, this message translates to:
  /// **'Ponsel, charger, dan power bank'**
  String get pdfPackPhone;

  /// No description provided for @pdfPackCash.
  ///
  /// In id, this message translates to:
  /// **'Uang tunai untuk tiket, parkir, dan jajanan'**
  String get pdfPackCash;

  /// No description provided for @pdfPackUmbrella.
  ///
  /// In id, this message translates to:
  /// **'Payung atau jas hujan'**
  String get pdfPackUmbrella;

  /// No description provided for @pdfPackSun.
  ///
  /// In id, this message translates to:
  /// **'Tabir surya, topi, dan air minum'**
  String get pdfPackSun;

  /// No description provided for @pdfPackBeach.
  ///
  /// In id, this message translates to:
  /// **'Baju ganti dan sandal untuk pantai'**
  String get pdfPackBeach;

  /// No description provided for @pdfPackMedicine.
  ///
  /// In id, this message translates to:
  /// **'Obat-obatan pribadi'**
  String get pdfPackMedicine;

  /// No description provided for @pdfWeatherPartlyCloudy.
  ///
  /// In id, this message translates to:
  /// **'Cerah berawan'**
  String get pdfWeatherPartlyCloudy;

  /// No description provided for @pdfWeatherDrizzle.
  ///
  /// In id, this message translates to:
  /// **'Gerimis'**
  String get pdfWeatherDrizzle;

  /// No description provided for @pdfWeatherShowers.
  ///
  /// In id, this message translates to:
  /// **'Hujan lokal'**
  String get pdfWeatherShowers;

  /// No description provided for @pdfMinutes.
  ///
  /// In id, this message translates to:
  /// **'{minutes} mnt'**
  String pdfMinutes(int minutes);

  /// No description provided for @pdfHours.
  ///
  /// In id, this message translates to:
  /// **'{hours} jam'**
  String pdfHours(int hours);

  /// No description provided for @pdfHoursMinutes.
  ///
  /// In id, this message translates to:
  /// **'{hours} j {minutes} mnt'**
  String pdfHoursMinutes(int hours, int minutes);

  /// No description provided for @pdfMapOffline.
  ///
  /// In id, this message translates to:
  /// **'Peta latar tidak tersedia (offline)'**
  String get pdfMapOffline;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
