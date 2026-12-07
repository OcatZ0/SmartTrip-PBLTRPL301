import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smarttrip_mobile/core/api/api_client.dart';
import 'package:smarttrip_mobile/core/error/api_failure.dart';
import 'package:smarttrip_mobile/models/trip.dart';
import 'package:smarttrip_mobile/services/trip_service.dart';
import 'package:smarttrip_mobile/services/visit_sync.dart';

import '../../helpers/test_doubles.dart';

/// Mimics `POST /itinerary-items/{id}/visit` with a `visited` body.
class FakeVisitRepository extends TripService {
  FakeVisitRepository({Map<int, bool>? serverVisited})
      : serverVisited = serverVisited ?? {},
        super(ApiClient(tokenStorage: InMemoryTokenStorage()));

  final Map<int, bool> serverVisited;
  bool isOffline = false;
  final refused = <int>{};
  final sent = <int>[];

  @override
  Future<DateTime?> setVisit(int itineraryItemsId, {required bool visited}) async {
    if (isOffline) throw const NetworkFailure();
    if (refused.contains(itineraryItemsId)) throw const ServerFailure(404);

    sent.add(itineraryItemsId);
    serverVisited[itineraryItemsId] = visited;
    return visited ? DateTime(2026, 10, 20, 10) : null;
  }
}

ItineraryItem item(int id, {bool visited = false}) => ItineraryItem(
      itineraryItemsId: id,
      visitOrder: id,
      isFromWishlist: false,
      visitedAt: visited ? DateTime(2026, 10, 20, 9) : null,
    );

Trip tripWith(List<ItineraryItem> items) => Trip(
      tripsId: 1,
      title: 'Trip',
      numDays: 1,
      budgetTotal: 1000000,
      startDate: DateTime(2026, 10, 20),
      dailyStartTime: '09:00',
      dailyEndTime: '19:00',
      days: [ItineraryDay(itineraryDaysId: 1, dayNumber: 1, items: items)],
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('marking a stop online sends one request and nothing is queued', () async {
    final repository = FakeVisitRepository();
    final sync = VisitSync(repository);

    final change = await sync.setVisited(item(1), visited: true);

    expect(change, isA<VisitSynced>());
    expect((change as VisitSynced).visitedAt, isNotNull);
    expect(repository.sent, [1]);
    expect(await sync.hasPending(), isFalse);
  });

  test('a mark made offline is queued and sent once the connection is back', () async {
    final repository = FakeVisitRepository()..isOffline = true;
    final sync = VisitSync(repository);

    final change = await sync.setVisited(item(1), visited: true);
    expect(change, isA<VisitQueued>());
    expect(await sync.hasPending(), isTrue);

    repository.isOffline = false;
    final applied = await sync.flush(tripWith([item(1)]));

    expect(applied.keys, [1]);
    expect(repository.serverVisited[1], isTrue);
    expect(await sync.hasPending(), isFalse);
  });

  test('a queued mark the server refuses is dropped without blocking the rest', () async {
    final repository = FakeVisitRepository()..isOffline = true;
    final sync = VisitSync(repository);
    await sync.setVisited(item(1), visited: true);
    await sync.setVisited(item(2), visited: true);
    await sync.setVisited(item(3), visited: true);

    repository
      ..isOffline = false
      ..refused.add(1);
    // Item 3 belongs to another trip, so it waits for that trip's flush.
    final applied = await sync.flush(tripWith([item(1), item(2)]));

    expect(applied.keys, [2]);
    expect(repository.serverVisited[2], isTrue);
    expect(await sync.hasPending(), isTrue);
    expect((await sync.flush(tripWith([item(3)]))).keys, [3]);
    expect(await sync.hasPending(), isFalse);
  });

  test('a visit the server refuses is undone on screen and the error is passed on', () async {
    final repository = _RefusingVisitRepository(tripWith([item(1)]));
    final container = ProviderContainer(overrides: [tripServiceProvider.overrideWithValue(repository)]);
    addTearDown(container.dispose);
    final subscription = container.listen(tripDetailProvider(1), (_, __) {});
    addTearDown(subscription.close);
    await container.read(tripDetailProvider(1).future);

    await expectLater(
      container.read(tripDetailProvider(1).notifier).setVisited(item(1), visited: true),
      throwsA(isA<ServerFailure>()),
    );

    final stop = container.read(tripDetailProvider(1)).requireValue.days.single.items.single;
    expect(stop.isVisited, isFalse);
  });
}

/// The stop was deleted on another device: the server answers 404.
class _RefusingVisitRepository extends FakeVisitRepository {
  _RefusingVisitRepository(this.trip);

  final Trip trip;

  @override
  Future<Trip> fetchTrip(int tripsId) async => trip;

  @override
  Future<DateTime?> setVisit(int itineraryItemsId, {required bool visited}) async {
    throw const ServerFailure(404);
  }
}
