import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smarttrip_mobile/core/api/api_client.dart';
import 'package:smarttrip_mobile/core/api/providers.dart';
import 'package:smarttrip_mobile/core/auth/session_controller.dart';
import 'package:smarttrip_mobile/core/notifications/local_notification_service.dart';
import 'package:smarttrip_mobile/l10n/app_localizations_id.dart';
import 'package:smarttrip_mobile/models/trip.dart';
import 'package:smarttrip_mobile/services/live_tracking_service.dart';

import '../../helpers/test_doubles.dart';

/// Location is on and allowed, so startDay gets as far as the geofences.
class _AllowedLocation extends GeolocatorPlatform {
  @override
  Future<bool> isLocationServiceEnabled() async => true;

  @override
  Future<LocationPermission> checkPermission() async => LocationPermission.always;
}

class _QuietNotifications extends LocalNotificationService {
  var cancelledAll = 0;

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> cancelAll() async => cancelledAll++;
}

Trip _tripWithDays(List<int> dayIds) => Trip(
      tripsId: 1,
      title: 'Trip',
      numDays: dayIds.length,
      budgetTotal: 1000000,
      startDate: DateTime(2026, 10, 20),
      dailyStartTime: '09:00',
      dailyEndTime: '19:00',
      days: [
        for (final (index, id) in dayIds.indexed) ItineraryDay(itineraryDaysId: id, dayNumber: index + 1, items: const []),
      ],
    );

void main() {
  late ProviderContainer container;
  late _QuietNotifications notifications;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    GeolocatorPlatform.instance = _AllowedLocation();
    notifications = _QuietNotifications();
    final storage = InMemoryTokenStorage();
    container = ProviderContainer(overrides: [
      tokenStorageProvider.overrideWithValue(storage),
      apiClientProvider.overrideWith(
        (ref) => ApiClient(
          tokenStorage: storage,
          dio: Dio()..httpClientAdapter = FakeHttpClientAdapter((_) => jsonResponse({}, 200)),
        ),
      ),
      localNotificationServiceProvider.overrideWithValue(notifications),
    ]);
    addTearDown(container.dispose);
  });

  Future<LiveTrackingService> tracking(Trip trip) async {
    await container.read(sessionControllerProvider.future);
    await container.read(sessionControllerProvider.notifier).signIn(testSession, remember: true);
    final service = container.read(liveTrackingServiceProvider);
    await service.startDay(trip, trip.days.first, AppLocalizationsId());
    expect(service.isTracking(2), isTrue);
    return service;
  }

  test('logging out stops tracking, forgets the day and cancels the reminders', () async {
    final service = await tracking(_tripWithDays([2]));

    await container.read(sessionControllerProvider.notifier).signOut();
    await Future<void>.delayed(Duration.zero);

    expect(service.isTracking(2), isFalse);
    expect(await service.savedActiveDay(), isNull);
    expect(notifications.cancelledAll, 1);
  });

  test('retrack keeps a day that is still there and stops when it is gone', () async {
    final service = await tracking(_tripWithDays([2, 3]));

    await service.retrack(_tripWithDays([2, 3]));
    expect(service.isTracking(2), isTrue);

    await service.retrack(_tripWithDays([4, 5]));
    expect(service.isTracking(2), isFalse);
    expect(await service.savedActiveDay(), isNull);
  });
}
