import '../core/config/app_config.dart';
import '../l10n/app_localizations.dart';

/// A trip's title for display; the API allows a trip without one.
String tripTitle(String title, AppLocalizations l10n) => title.isEmpty ? l10n.tripUntitled : title;

// Laravel's `decimal:7` casts arrive as strings, plain numbers as num.
double? _toDouble(Object? value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}

DateTime? _toDate(Object? value) {
  if (value == null) return null;
  final parsed = DateTime.tryParse(value.toString());
  if (parsed == null) return null;
  // start_date is a calendar date; keep it free of timezone shifts.
  return DateTime(parsed.year, parsed.month, parsed.day);
}

/// Interest category from `GET /api/categories`, also embedded in each
/// catalog place.
class TripCategory {
  const TripCategory({
    required this.categoriesId,
    required this.nameId,
    required this.nameEn,
    this.slug = '',
    this.iconSymbol,
    this.iconTone,
  });

  factory TripCategory.fromJson(Map<String, dynamic> json) {
    return TripCategory(
      categoriesId: json['categories_id'] as int,
      nameId: json['name_id'] as String,
      nameEn: json['name_en'] as String? ?? json['name_id'] as String,
      slug: json['slug'] as String? ?? '',
      iconSymbol: json['icon_symbol'] as String?,
      iconTone: json['icon_tone'] as String?,
    );
  }

  final int categoriesId;
  final String nameId;
  final String nameEn;

  /// Admin-set icon key, drawn with [categoryIcon]. Only sent by
  /// `GET /api/categories`, not inside catalog places.
  final String? iconSymbol;

  /// Colour family of the icon (blue, green, ...), drawn with [categoryTone].
  final String? iconTone;

  /// The `GET /api/places?category=` filter value.
  final String slug;

  String localizedName(String languageCode) => languageCode == 'en' ? nameEn : nameId;
}

/// One row of `GET /api/trips`, for picking a trip to add a place to.
class TripSummary {
  const TripSummary({
    required this.tripsId,
    required this.title,
    required this.numDays,
    this.startDate,
    this.hasItinerary = false,
    this.isFinished = false,
  });

  factory TripSummary.fromJson(Map<String, dynamic> json) {
    return TripSummary(
      tripsId: json['trips_id'] as int,
      title: json['title'] as String? ?? '',
      numDays: (json['num_days'] as num?)?.toInt() ?? 0,
      startDate: _toDate(json['start_date']),
      hasItinerary: ((json['days_count'] as num?) ?? 0) > 0,
      isFinished: (json['summary'] as Map?)?['status'] == 'selesai',
    );
  }

  final int tripsId;
  final String title;
  final int numDays;
  final DateTime? startDate;

  /// A place added after generating only counts once the itinerary is
  /// generated again.
  final bool hasItinerary;

  /// Its last day is over (server status "selesai"): no new places go in.
  final bool isFinished;
}

/// Profile defaults (`GET /api/profile/preferences`) used to pre-fill step 3.
class PreferenceDefaults {
  const PreferenceDefaults({required this.categoryIds, required this.weights, this.savedRatings});

  factory PreferenceDefaults.fromJson(Map<String, dynamic> json) {
    final categories = (json['categories'] as List? ?? const [])
        .cast<Map<String, dynamic>>()
        .map((category) => category['categories_id'] as int)
        .toSet();
    final weights = [
      _toDouble(json['default_weight_kategori']),
      _toDouble(json['default_weight_jarak']),
      _toDouble(json['default_weight_anggaran']),
      _toDouble(json['default_weight_rating']),
    ];

    final savedRatings = [
      _toDouble(json['default_rating_kategori']),
      _toDouble(json['default_rating_jarak']),
      _toDouble(json['default_rating_anggaran']),
      _toDouble(json['default_rating_rating']),
    ];

    return PreferenceDefaults(
      categoryIds: categories,
      weights: weights.contains(null) ? null : weights.cast<double>(),
      savedRatings: savedRatings.contains(null) ? null : savedRatings.cast<double>(),
    );
  }

  final Set<int> categoryIds;

  /// Normalized weights (sum 1) in kategori, jarak, anggaran, rating order,
  /// or null when the profile has none yet.
  final List<double>? weights;

  /// The four 0-10 sliders as they were last saved, or null for a profile
  /// saved before the server kept them.
  final List<double>? savedRatings;

  /// The sliders to show: [savedRatings], or for an older profile [weights]
  /// scaled back around an average of 5, so the equal weights of the
  /// onboarding defaults read 5/10 ("Sedang") again instead of all 10.
  List<double> get ratings {
    final saved = savedRatings;
    if (saved != null) return [...saved];

    final values = weights;
    if (values == null || values.every((weight) => weight <= 0)) return [5, 5, 5, 5];

    return [for (final weight in values) (weight * values.length * 5).clamp(0, 10).roundToDouble()];
  }
}

/// The subset of a `places` row the trip screens need. [placesId] is null for
/// a custom wishlist pin, which has no `places` row.
class TripPlace {
  const TripPlace({
    required this.placesId,
    required this.name,
    required this.type,
    required this.lat,
    required this.lng,
    this.address,
    this.kecamatan,
    this.photoUrl,
    this.estimatedVisitMinutes,
    this.isOutdoor = false,
    this.rating,
    this.estimatedCostIdr,
    this.budgetCostIdr,
    this.topsisScore,
    this.openingHours,
  });

  factory TripPlace.fromJson(Map<String, dynamic> json) {
    return TripPlace(
      placesId: json['places_id'] as int?,
      name: json['name'] as String,
      type: json['type'] as String? ?? '',
      lat: _toDouble(json['lat']) ?? 0,
      lng: _toDouble(json['lng']) ?? 0,
      address: json['address'] as String?,
      kecamatan: json['kecamatan'] as String?,
      photoUrl: AppConfig.resolveMediaUrl(json['photo_url'] as String?),
      estimatedVisitMinutes: json['estimated_visit_minutes'] as int?,
      isOutdoor: json['is_outdoor'] as bool? ?? false,
      rating: _toDouble(json['rating']),
      estimatedCostIdr: (json['estimated_cost_idr'] as num?)?.toInt(),
      budgetCostIdr: (json['budget_cost_idr'] as num?)?.toInt(),
      topsisScore: _toDouble(json['topsis_score']),
      openingHours: json['opening_hours'] as Map<String, dynamic>?,
    );
  }

  final int? placesId;
  final String name;
  final String type;
  final double lat;
  final double lng;
  final String? address;
  final String? kecamatan;
  final String? photoUrl;
  final int? estimatedVisitMinutes;
  final bool isOutdoor;
  final double? rating;

  /// Null when unknown, 0 when free.
  final int? estimatedCostIdr;

  /// What the itinerary counted for the place against the budget: its price,
  /// or the server's guess when that is unknown. Only on a trip's stops.
  final int? budgetCostIdr;

  /// 0-1, only on a swap candidate (D2): how well it fits the trip.
  final double? topsisScore;

  /// Stored hours per day, Monday first: {"mon": [["09:00", "19:00"]], "sat": []};
  /// a day left out is unknown. Null when unknown or not sent.
  final Map<String, dynamic>? openingHours;
}

/// One of the top-3 hotels from `GET /api/trips/{id}/hotel-options`.
class HotelOption {
  const HotelOption({required this.place, required this.rank});

  final TripPlace place;
  final int rank;
}

class ItineraryItem {
  const ItineraryItem({
    required this.itineraryItemsId,
    required this.visitOrder,
    required this.isFromWishlist,
    this.place,
    this.polylineToHere,
    this.visitedAt,
    this.plannedStart,
    this.isLunch = false,
  });

  factory ItineraryItem.fromJson(Map<String, dynamic> json) {
    final place = json['place'];
    final customName = json['custom_name'] as String?;
    final visitedAt = json['visited_at'];

    TripPlace? stopPlace;
    if (place is Map<String, dynamic>) {
      stopPlace = TripPlace.fromJson(place);
    } else if (customName != null) {
      stopPlace = TripPlace(
        placesId: null,
        name: customName,
        type: '',
        lat: _toDouble(json['custom_lat']) ?? 0,
        lng: _toDouble(json['custom_lng']) ?? 0,
        estimatedVisitMinutes: json['custom_visit_minutes'] as int?,
      );
    }

    return ItineraryItem(
      itineraryItemsId: json['itinerary_items_id'] as int,
      visitOrder: json['visit_order'] as int,
      isFromWishlist: json['source'] == 'wishlist',
      place: stopPlace,
      polylineToHere: json['polyline_to_here'] as String?,
      visitedAt: visitedAt == null ? null : DateTime.tryParse(visitedAt.toString()),
      plannedStart: json['planned_start'] as String?,
      isLunch: json['is_lunch'] as bool? ?? false,
    );
  }

  final int itineraryItemsId;
  final int visitOrder;
  final bool isFromWishlist;
  final TripPlace? place;
  final String? polylineToHere;
  final DateTime? visitedAt;

  /// "HH:MM" the server planned this stop to start; null when it has none.
  final String? plannedStart;

  /// The stop the server planned as lunch.
  final bool isLunch;

  bool get isVisited => visitedAt != null;

  ItineraryItem copyWith({DateTime? Function()? visitedAt}) {
    return ItineraryItem(
      itineraryItemsId: itineraryItemsId,
      visitOrder: visitOrder,
      isFromWishlist: isFromWishlist,
      place: place,
      polylineToHere: polylineToHere,
      visitedAt: visitedAt == null ? this.visitedAt : visitedAt(),
      plannedStart: plannedStart,
      isLunch: isLunch,
    );
  }
}

class ItineraryDay {
  const ItineraryDay({
    required this.itineraryDaysId,
    required this.dayNumber,
    required this.items,
    this.start,
    this.end,
    this.hasOwnEnd = false,
    this.polylineToEnd,
    this.plannedEnd,
    this.plannedLunchBreak,
  });

  factory ItineraryDay.fromJson(Map<String, dynamic> json) {
    final items = (json['items'] as List? ?? const [])
        .cast<Map<String, dynamic>>()
        .map(ItineraryItem.fromJson)
        .toList()
      ..sort((a, b) => a.visitOrder.compareTo(b.visitOrder));

    return ItineraryDay(
      itineraryDaysId: json['itinerary_days_id'] as int,
      dayNumber: json['day_number'] as int,
      items: items,
      start: TripHotel.fromPoint(json['start']),
      end: TripHotel.fromPoint(json['end']),
      hasOwnEnd: json['has_own_end'] as bool? ?? false,
      polylineToEnd: json['polyline_to_end'] as String?,
      plannedEnd: json['planned_end'] as String?,
      plannedLunchBreak: json['planned_lunch_break'] as String?,
    );
  }

  final int itineraryDaysId;
  final int dayNumber;
  final List<ItineraryItem> items;

  /// Every stop of the day is visited.
  bool get isDone => items.isNotEmpty && items.every((item) => item.isVisited);

  /// Where the day starts; null until a hotel is picked in step 4.
  final TripHotel? start;

  /// Where the day ends: its own point, or [start] when [hasOwnEnd] is false.
  final TripHotel? end;
  final bool hasOwnEnd;

  /// Route from the last stop to [end].
  final String? polylineToEnd;

  /// "HH:MM" the server planned the day back at [end].
  final String? plannedEnd;

  /// "HH:MM" a free lunch hour starts, when no eatery is booked for lunch.
  final String? plannedLunchBreak;

  ItineraryDay withItems(List<ItineraryItem> items) {
    return ItineraryDay(
      itineraryDaysId: itineraryDaysId,
      dayNumber: dayNumber,
      items: items,
      start: start,
      end: end,
      hasOwnEnd: hasOwnEnd,
      polylineToEnd: polylineToEnd,
      plannedEnd: plannedEnd,
      plannedLunchBreak: plannedLunchBreak,
    );
  }
}

/// Where a day starts or ends: a catalog hotel ([placesId]) or a custom pin.
class TripHotel {
  const TripHotel({required this.name, required this.lat, required this.lng, this.placesId});

  /// A day's `start` / `end` from `GET /api/trips/{id}`.
  static TripHotel? fromPoint(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final lat = _toDouble(json['lat']);
    final lng = _toDouble(json['lng']);
    if (lat == null || lng == null) return null;
    return TripHotel(
      name: json['name'] as String? ?? '',
      lat: lat,
      lng: lng,
      placesId: (json['places_id'] as num?)?.toInt(),
    );
  }

  final String name;
  final double lat;
  final double lng;
  final int? placesId;

  /// The body `PUT /trips/{id}/days/{day}/points` takes for this point.
  Map<String, dynamic> toPointJson() {
    final id = placesId;
    return id != null ? {'places_id': id} : {'custom_name': name, 'custom_lat': lat, 'custom_lng': lng};
  }
}

/// `GET /api/trips/{id}` with its itinerary.
class Trip {
  const Trip({
    required this.tripsId,
    required this.title,
    required this.numDays,
    required this.budgetTotal,
    required this.startDate,
    required this.dailyStartTime,
    required this.dailyEndTime,
    required this.days,
  });

  factory Trip.fromJson(Map<String, dynamic> json) {
    final days = (json['days'] as List? ?? const [])
        .cast<Map<String, dynamic>>()
        .map(ItineraryDay.fromJson)
        .toList()
      ..sort((a, b) => a.dayNumber.compareTo(b.dayNumber));

    return Trip(
      tripsId: json['trips_id'] as int,
      title: json['title'] as String? ?? '',
      numDays: json['num_days'] as int,
      budgetTotal: json['budget_total'] as int,
      startDate: _toDate(json['start_date']) ?? DateTime.now(),
      dailyStartTime: json['daily_start_time'] as String? ?? '09:00',
      dailyEndTime: json['daily_end_time'] as String? ?? '19:00',
      days: days,
    );
  }

  final int tripsId;
  final String title;
  final int numDays;
  final int budgetTotal;
  final DateTime startDate;
  final String dailyStartTime;
  final String dailyEndTime;
  /// One row per trip day from the start, so an empty itinerary is days
  /// without stops, not no days.
  final List<ItineraryDay> days;

  /// Where day 1 starts: the hotel picked first.
  TripHotel? get hotel => days.isEmpty ? null : days.first.start;

  bool get hasStops => days.any((day) => day.items.isNotEmpty);

  DateTime dateOfDay(int dayNumber) => startDate.add(Duration(days: dayNumber - 1));

  Trip withDay(ItineraryDay day) {
    return Trip(
      tripsId: tripsId,
      title: title,
      numDays: numDays,
      budgetTotal: budgetTotal,
      startDate: startDate,
      dailyStartTime: dailyStartTime,
      dailyEndTime: dailyEndTime,
      days: [
        for (final existing in days)
          existing.itineraryDaysId == day.itineraryDaysId ? day : existing,
      ],
    );
  }
}

/// Day flags that only `POST /generate` reports (US4 edge cases).
class GeneratedDayFlags {
  const GeneratedDayFlags({required this.isOverpacked, required this.isShortOfPlaces});

  final bool isOverpacked;
  final bool isShortOfPlaces;
}

class GenerateResult {
  const GenerateResult({required this.dayFlags, required this.droppedWishlistCount, this.closedWishlistCount = 0});

  factory GenerateResult.fromJson(Map<String, dynamic> json) {
    final days = (json['days'] as List? ?? const []).cast<Map<String, dynamic>>();
    return GenerateResult(
      dayFlags: {
        for (final day in days)
          day['day_number'] as int: GeneratedDayFlags(
            isOverpacked: day['padat'] == true,
            isShortOfPlaces: day['tidak_muat'] == true,
          ),
      },
      droppedWishlistCount: (json['dropped_wishlist_places'] as List? ?? const []).length,
      closedWishlistCount: (json['closed_wishlist_places'] as List? ?? const []).length,
    );
  }

  final Map<int, GeneratedDayFlags> dayFlags;
  final int droppedWishlistCount;

  /// Wishlist places closed on every day of the trip, left out.
  final int closedWishlistCount;
}

/// One place in a trip's wishlist (step C2), from `GET /api/trips/{id}/wishlist`:
/// a catalog place, or a custom pin with its own name, spot and visit length.
class TripWishlistItem {
  const TripWishlistItem({
    required this.id,
    required this.name,
    required this.visitMinutes,
    this.placesId,
    this.type,
    this.photoUrl,
  });

  factory TripWishlistItem.fromJson(Map<String, dynamic> json) {
    final place = (json['place'] as Map?)?.cast<String, dynamic>();
    if (place != null) {
      return TripWishlistItem(
        id: json['trip_wishlist_places_id'] as int,
        placesId: place['places_id'] as int?,
        name: place['name'] as String? ?? '',
        type: place['type'] as String?,
        photoUrl: AppConfig.resolveMediaUrl(place['photo_url'] as String?),
        // The itinerary falls back to 60 minutes for a place without one.
        visitMinutes: (place['estimated_visit_minutes'] as num?)?.toInt() ?? 60,
      );
    }

    return TripWishlistItem(
      id: json['trip_wishlist_places_id'] as int,
      name: json['custom_name'] as String? ?? '',
      visitMinutes: (json['custom_visit_minutes'] as num?)?.toInt() ?? 60,
    );
  }

  /// `trip_wishlist_places_id`, used to remove it.
  final int id;

  /// Null for a custom pin.
  final int? placesId;
  final String name;
  final String? type;
  final String? photoUrl;
  final int visitMinutes;

  bool get isCustomPin => placesId == null;
}

/// Someone the owner shared the trip with, read-only (F015,
/// `GET /api/trips/{id}/viewers`).
class TripViewer {
  const TripViewer({required this.usersId, required this.name, required this.email});

  factory TripViewer.fromJson(Map<String, dynamic> json) {
    return TripViewer(
      usersId: json['users_id'] as int,
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
    );
  }

  final int usersId;
  final String name;
  final String email;
}

/// A trip someone else shared with the user as a viewer (F016,
/// `GET /api/trips/shared`).
class SharedTripSummary {
  const SharedTripSummary({
    required this.tripsId,
    required this.title,
    required this.numDays,
    required this.ownerName,
    this.startDate,
    this.hasItinerary = false,
  });

  factory SharedTripSummary.fromJson(Map<String, dynamic> json) {
    final owner = json['owner'];
    return SharedTripSummary(
      tripsId: json['trips_id'] as int,
      title: (json['title'] as String?)?.trim() ?? '',
      numDays: (json['num_days'] as num?)?.toInt() ?? 0,
      ownerName: owner is Map ? owner['name'] as String? ?? '' : '',
      startDate: _toDate(json['start_date']),
      hasItinerary: ((json['days_count'] as num?) ?? 0) > 0,
    );
  }

  final int tripsId;
  final String title;
  final int numDays;
  final String ownerName;
  final DateTime? startDate;
  final bool hasItinerary;
}
