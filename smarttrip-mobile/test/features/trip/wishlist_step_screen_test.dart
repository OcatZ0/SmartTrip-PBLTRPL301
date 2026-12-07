import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smarttrip_mobile/core/error/api_failure.dart';
import 'package:smarttrip_mobile/core/theme/app_theme.dart';
import 'package:smarttrip_mobile/l10n/app_localizations.dart';
import 'package:smarttrip_mobile/models/place.dart';
import 'package:smarttrip_mobile/models/trip.dart';
import 'package:smarttrip_mobile/screens/trip/wishlist_step_screen.dart';

import '../../helpers/catalog_doubles.dart';

/// The first page request fails, after its gate opens.
class _FirstPageFails extends FakePlaceService {
  @override
  Future<CatalogPage> fetchPlaces({
    required int page,
    String search = '',
    String? categorySlug,
    String? type,
    String? kecamatan,
  }) async {
    final isFirst = calls.isEmpty;
    final result = await super.fetchPlaces(
      page: page,
      search: search,
      categorySlug: categorySlug,
      type: type,
      kecamatan: kecamatan,
    );
    if (isFirst) throw const NetworkFailure();
    return result;
  }
}

void main() {
  testWidgets('a filter picked while a page loads reloads for it and hides the old page error', (tester) async {
    tester.view.physicalSize = const Size(412, 1400) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final catalog = _FirstPageFails()
      ..total = 1
      ..gate = Completer<void>();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...catalogOverrides(catalog: catalog),
          tripWishlistProvider.overrideWith((ref, tripsId) async => const <TripWishlistItem>[]),
          heartedPlacesProvider.overrideWith((ref) async => const <CatalogPlace>[]),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('id'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const WishlistStepScreen(tripsId: 5),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Pantai'));
    catalog.gate!.complete();
    await tester.pumpAndSettle();

    expect(catalog.calls.map((call) => call.categorySlug), [null, 'pantai']);
    expect(find.text('Tempat 1'), findsOneWidget);
    expect(find.textContaining('Tidak dapat terhubung'), findsNothing);
  });
}
