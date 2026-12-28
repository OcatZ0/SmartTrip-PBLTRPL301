import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smarttrip_mobile/core/auth/session_controller.dart';
import 'package:smarttrip_mobile/core/error/api_failure.dart';
import 'package:smarttrip_mobile/core/notifications/local_notification_service.dart';
import 'package:smarttrip_mobile/core/theme/app_theme.dart';
import 'package:smarttrip_mobile/l10n/app_localizations.dart';
import 'package:smarttrip_mobile/models/trip.dart';
import 'package:smarttrip_mobile/screens/live_trip/live_map_screen.dart';
import 'package:smarttrip_mobile/screens/live_trip/widgets/confetti_burst.dart';
import 'package:smarttrip_mobile/screens/trip/itinerary_screen.dart';
import 'package:smarttrip_mobile/services/live_tracking_service.dart';
import 'package:smarttrip_mobile/services/trip_service.dart';
import 'package:smarttrip_mobile/services/weather_service.dart';

import '../../helpers/catalog_doubles.dart';
import '../../helpers/test_doubles.dart';

class _AllowedLocation extends GeolocatorPlatform {
  _AllowedLocation([this.positions = const Stream.empty()]);

  final Stream<Position> positions;

  @override
  Future<bool> isLocationServiceEnabled() async => true;

  @override
  Future<LocationPermission> checkPermission() async => LocationPermission.always;

  @override
  Stream<Position> getPositionStream({LocationSettings? locationSettings}) => positions;
}

class _QuietNotifications extends LocalNotificationService {
  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> cancelAll() async {}

  @override
  Future<void> scheduleDayReminders({
    required int tripsId,
    required List<({DateTime at, String title, String body})> days,
    required String channelName,
    required String channelDescription,
  }) async {}

  @override
  Future<void> scheduleWeatherReminder({
    required int tripsId,
    required DateTime startDate,
    required String title,
    required String body,
    required String channelName,
    required String channelDescription,
  }) async {}
}

/// Two days with two stops each; day 1 has one stop left to visit.
Trip _trip() => Trip(
      tripsId: 1,
      title: 'Trip Batam',
      numDays: 2,
      budgetTotal: 1000000,
      startDate: DateTime(2026, 12, 22),
      dailyStartTime: '09:00',
      dailyEndTime: '19:00',
      days: [
        for (final day in [1, 2])
          ItineraryDay(
            itineraryDaysId: day,
            dayNumber: day,
            items: [
              for (final order in [1, 2])
                ItineraryItem(
                  itineraryItemsId: day * 10 + order,
                  visitOrder: order,
                  isFromWishlist: true,
                  visitedAt: order == 1 ? DateTime(2026, 12, 22, 10) : null,
                  place: TripPlace(
                    placesId: day * 10 + order,
                    name: 'Tempat $day$order',
                    type: 'attraction',
                    lat: 1.1 + order / 100,
                    lng: 104.0 + day / 100,
                  ),
                ),
            ],
          ),
      ],
    );

class _VisitTripService extends FakeTripService {
  bool refuse = false;

  @override
  Future<Trip> fetchTrip(int tripsId) async => _trip();

  @override
  Future<DateTime?> setVisit(int itineraryItemsId, {required bool visited}) async {
    if (refuse) throw const ServerFailure(500);
    return visited ? DateTime(2026, 12, 22, 12) : null;
  }
}

late ProviderContainer _container;

Future<_VisitTripService> _pump(WidgetTester tester, String location, {bool reduceMotion = false}) async {
  tester.view.physicalSize = const Size(412, 1100) * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);

  final trips = _VisitTripService();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        tripServiceProvider.overrideWithValue(trips),
        tripForecastProvider.overrideWith((ref, tripsId) async => null),
        localNotificationServiceProvider.overrideWithValue(_QuietNotifications()),
        sessionControllerProvider.overrideWith(() => FakeSessionController(testUser)),
      ],
      child: MaterialApp.router(
        theme: AppTheme.light(),
        locale: const Locale('id'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
          child: child!,
        ),
        routerConfig: GoRouter(
          initialLocation: location,
          routes: [
            GoRoute(path: '/', builder: (_, __) => const Text('katalog')),
            GoRoute(path: '/trips', builder: (_, __) => const Text('daftar trip')),
            GoRoute(
              path: '/trips/:id',
              builder: (_, state) => ItineraryScreen(
                tripsId: 1,
                initialDay: int.tryParse(state.uri.queryParameters['day'] ?? '') ?? 1,
              ),
            ),
            GoRoute(
              path: '/trips/:id/days/:day/map',
              builder: (_, state) => LiveMapScreen(tripsId: 1, dayNumber: int.parse(state.pathParameters['day']!)),
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  _container = ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));
  return trips;
}

/// Marks the stop still open, the one the map has selected.
Future<void> _finishDay(WidgetTester tester) async {
  await tester.tap(find.text('Selesai Dikunjungi'));
  await tester.pump();
}

void main() {
  setUpAll(loadAppFont);
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    GeolocatorPlatform.instance = _AllowedLocation();
  });

  testWidgets('the last visit celebrates, stops tracking and leads to the next day', (tester) async {
    await _pump(tester, '/trips/1');
    await tester.tap(find.text('Buka Rute Peta Live'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mulai Hari Ini'));
    await tester.pumpAndSettle();
    final tracking = _container.read(liveTrackingServiceProvider);
    expect(tracking.isTracking(1), isTrue);
    expect(find.text('Perjalanan hari ini selesai!'), findsNothing);

    await _finishDay(tester);
    expect(find.byType(ConfettiBurst), findsOneWidget);
    await tester.pumpAndSettle();

    expect(find.text('Perjalanan hari ini selesai!'), findsOneWidget);
    expect(find.text('2 tempat di Hari 1 sudah kamu kunjungi.'), findsOneWidget);
    expect(tracking.isTracking(1), isFalse);
    expect(await tracking.savedActiveDay(), isNull);
    expect(find.text('Hentikan'), findsNothing);
    expect(find.text('Mulai Hari Ini'), findsNothing);

    await tester.tap(find.text('Lihat Hari 2'));
    await tester.pumpAndSettle();
    expect(find.byType(ItineraryScreen), findsOneWidget);
    expect(find.text('Tempat 21'), findsOneWidget);
    expect(find.text('Tempat 11'), findsNothing);
  });

  testWidgets('the chip waits for a first location before it says tracking is on', (tester) async {
    final positions = StreamController<Position>();
    addTearDown(positions.close);
    GeolocatorPlatform.instance = _AllowedLocation(positions.stream);
    await _pump(tester, '/trips/1');
    await tester.tap(find.text('Buka Rute Peta Live'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mulai Hari Ini'));
    await tester.pumpAndSettle();

    // Both the chip on the map and the bar under it.
    expect(find.text('Mencari lokasi...'), findsNWidgets(2));
    expect(find.text('Tracking aktif'), findsNothing);

    positions.add(Position.fromMap({'latitude': 1.11, 'longitude': 104.01, 'timestamp': 0}));
    await tester.pumpAndSettle();
    expect(find.text('Tracking aktif'), findsNWidgets(2));
    expect(find.text('Mencari lokasi...'), findsNothing);
  });

  testWidgets('the last day leads back to Trip Saya', (tester) async {
    await _pump(tester, '/trips/1/days/2/map');
    await _finishDay(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Kembali ke Trip Saya'));
    await tester.pumpAndSettle();
    expect(find.text('daftar trip'), findsOneWidget);
  });

  testWidgets('a refused mark takes the done card away again and keeps tracking', (tester) async {
    final trips = await _pump(tester, '/trips/1/days/1/map');
    await tester.tap(find.text('Mulai Hari Ini'));
    await tester.pumpAndSettle();
    trips.refuse = true;

    await _finishDay(tester);
    await tester.pumpAndSettle();

    expect(find.text('Perjalanan hari ini selesai!'), findsNothing);
    expect(find.byType(ConfettiBurst), findsNothing);
    expect(_container.read(liveTrackingServiceProvider).isTracking(1), isTrue);
    await _container.read(liveTrackingServiceProvider).stop();
  });

  testWidgets('with less motion the done card is simply there', (tester) async {
    await _pump(tester, '/trips/1/days/1/map', reduceMotion: true);
    await _finishDay(tester);
    await tester.pump();

    expect(find.text('Perjalanan hari ini selesai!'), findsOneWidget);
    final scale = tester.widget<ScaleTransition>(
      find.ancestor(of: find.byIcon(Icons.check_rounded), matching: find.byType(ScaleTransition)).first,
    );
    expect(scale.scale.value, 1);
    await tester.pumpAndSettle();
  });

  testWidgets('back from a trip just generated opens Trip Saya, with the arrow and the phone button', (tester) async {
    await _pump(tester, '/trips/1');
    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();
    expect(find.text('daftar trip'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await _pump(tester, '/trips/1');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('daftar trip'), findsOneWidget);
  });
}
