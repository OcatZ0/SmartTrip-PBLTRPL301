import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smarttrip_mobile/core/theme/app_theme.dart';
import 'package:smarttrip_mobile/l10n/app_localizations.dart';
import 'package:smarttrip_mobile/models/trip.dart';
import 'package:smarttrip_mobile/screens/trip/swap_place_screen.dart';
import 'package:smarttrip_mobile/services/trip_service.dart';
import 'package:smarttrip_mobile/widgets/primary_button.dart';

import '../../helpers/catalog_doubles.dart';
import '../../helpers/test_doubles.dart';

TripPlace _place(int id, String name, {bool outdoor = false, double? score}) =>
    TripPlace(placesId: id, name: name, type: 'attraction', lat: 1.1, lng: 104.0, isOutdoor: outdoor, topsisScore: score);

class _SwapTripService extends FakeTripService {
  _SwapTripService(this.candidates);

  final List<TripPlace> candidates;

  @override
  Future<List<TripPlace>> fetchSwapCandidates(int itineraryItemsId) async => candidates;

  @override
  Future<List<TripPlace>> searchPlaces(String query) async => [_place(7, 'Tugu Kepri'), _place(8, 'Tugu Baru')];
}

Future<void> _open(WidgetTester tester, List<TripPlace> candidates, {bool rain = false, Set<int> used = const {}}) async {
  tester.view.physicalSize = const Size(412, 1600) * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [tripServiceProvider.overrideWithValue(_SwapTripService(candidates))],
      child: MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('id'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SwapPlaceScreen(
          item: ItineraryItem(
            itineraryItemsId: 5,
            visitOrder: 1,
            isFromWishlist: false,
            place: _place(1, 'Dataran Engku Putri', outdoor: true),
          ),
          preferIndoor: rain,
          usedPlaceIds: used,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadAppFont);

  testWidgets('on a rainy day the note does not promise indoor places that are not there', (tester) async {
    await _open(tester, [_place(2, 'Pantai Luar', outdoor: true, score: 0.4)], rain: true);

    expect(find.textContaining('ada di atas'), findsNothing);
    expect(find.textContaining('belum ada tempat dalam ruangan yang cocok untuk mengganti Dataran Engku Putri'), findsOneWidget);
  });

  testWidgets('on a rainy day with an indoor candidate the note still points to the top of the list', (tester) async {
    await _open(tester, [_place(2, 'Mall Dalam', score: 0.6)], rain: true);

    expect(find.textContaining('ada di atas'), findsOneWidget);
  });

  testWidgets('a candidate that matches 0% is not called the top pick', (tester) async {
    await _open(tester, [_place(2, 'Pantai Luar', outdoor: true, score: 0)]);

    expect(find.text('Cocok 0%'), findsOneWidget);
    expect(find.text('Rekomendasi Utama'), findsNothing);
  });

  testWidgets('a search result already in the trip is marked and cannot be picked', (tester) async {
    await _open(tester, [_place(2, 'Mall Dalam', score: 0.6)], used: {7});

    await tester.tap(find.text('Cari Manual'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'tugu');
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.text('Sudah ada di trip ini'), findsOneWidget);
    await tester.tap(find.text('Tugu Kepri'));
    await tester.pumpAndSettle();
    expect(tester.widget<PrimaryButton>(find.byType(PrimaryButton)).onPressed, isNull);

    await tester.tap(find.text('Tugu Baru'));
    await tester.pumpAndSettle();
    expect(tester.widget<PrimaryButton>(find.byType(PrimaryButton)).onPressed, isNotNull);
  });
}
