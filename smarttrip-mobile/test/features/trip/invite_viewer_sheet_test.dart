import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smarttrip_mobile/core/error/api_failure.dart';
import 'package:smarttrip_mobile/core/theme/app_theme.dart';
import 'package:smarttrip_mobile/l10n/app_localizations.dart';
import 'package:smarttrip_mobile/models/trip.dart';
import 'package:smarttrip_mobile/screens/trip/widgets/invite_viewer_sheet.dart';
import 'package:smarttrip_mobile/services/trip_service.dart';

import '../../helpers/catalog_doubles.dart';
import '../../helpers/test_doubles.dart';

const _budi = TripViewer(usersId: 2, name: 'Budi', email: 'budi@mail.com');

class _ViewerTripService extends FakeTripService {
  final viewers = <TripViewer>[_budi];
  final removed = <int>[];
  final invited = <String>[];
  bool linkDisabled = false;

  @override
  Future<List<TripViewer>> fetchViewers(int tripsId) async => List.of(viewers);

  @override
  Future<String> inviteViewer(int tripsId, String email) async {
    if (email == 'saya@mail.com') {
      throw const ValidationFailure('Tidak bisa mengundang diri sendiri sebagai viewer.', {
        'email': ['Tidak bisa mengundang diri sendiri sebagai viewer.'],
      });
    }
    invited.add(email);
    return 'tok123';
  }

  @override
  Future<void> removeViewer(int tripsId, int usersId) async => removed.add(usersId);

  @override
  Future<String> createViewerInviteLink(int tripsId) async => 'tok123';

  @override
  Future<void> disableViewerInviteLink(int tripsId) async => linkDisabled = true;
}

Future<_ViewerTripService> _open(WidgetTester tester, {Locale locale = const Locale('id')}) async {
  tester.view.physicalSize = const Size(412, 1600) * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);

  final trips = _ViewerTripService();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [tripServiceProvider.overrideWithValue(trips)],
      child: MaterialApp(
        theme: AppTheme.light(),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: InviteViewerSheet(tripsId: 5)),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return trips;
}

void main() {
  setUpAll(loadAppFont);

  testWidgets('an email invite sends the link and adds nobody to the list yet', (tester) async {
    final trips = await _open(tester);
    expect(find.text('Budi'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'sari@mail.com');
    await tester.tap(find.text('Kirim Undangan'));
    await tester.pumpAndSettle();

    expect(trips.invited, ['sari@mail.com']);
    expect(find.text('Sari'), findsNothing);
    expect(find.textContaining('/undangan/tok123'), findsOneWidget);
    // Inside the sheet: a snackbar would show on the page behind it, where the sheet covers it.
    expect(
      find.descendant(of: find.byType(InviteViewerSheet), matching: find.textContaining('Undangan dikirim ke sari@mail.com')),
      findsOneWidget,
    );
  });

  testWidgets('follows the app language', (tester) async {
    await _open(tester, locale: const Locale('en'));

    expect(find.text('Invite to Itinerary'), findsOneWidget);
    expect(find.text('Send Invite'), findsOneWidget);
    expect(find.text('Kirim Undangan'), findsNothing);
  });

  testWidgets('shows the API reason when the invite is refused', (tester) async {
    await _open(tester);

    await tester.enterText(find.byType(TextField), 'saya@mail.com');
    await tester.tap(find.text('Kirim Undangan'));
    await tester.pumpAndSettle();

    expect(find.text('Tidak bisa mengundang diri sendiri sebagai viewer.'), findsOneWidget);
  });

  testWidgets('rejects a malformed email without calling the API', (tester) async {
    await _open(tester);

    await tester.enterText(find.byType(TextField), 'bukan-email');
    await tester.tap(find.text('Kirim Undangan'));
    await tester.pumpAndSettle();

    expect(find.text('Masukkan email yang valid.'), findsOneWidget);
  });

  testWidgets('revokes a viewer', (tester) async {
    final trips = await _open(tester);

    await tester.tap(find.byTooltip('Cabut akses'));
    await tester.pumpAndSettle();
    expect(find.text('Cabut akses Budi?'), findsOneWidget);
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(trips.removed, isEmpty);
    expect(find.text('Budi'), findsOneWidget);

    await tester.tap(find.byTooltip('Cabut akses'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cabut Akses'));
    await tester.pumpAndSettle();

    expect(trips.removed, [2]);
    expect(find.text('Budi'), findsNothing);
    expect(find.text('Belum ada viewer.'), findsOneWidget);
  });

  testWidgets('creates and then disables the invite link', (tester) async {
    final trips = await _open(tester);

    await tester.tap(find.text('Buat tautan undangan'));
    await tester.pumpAndSettle();
    expect(find.textContaining('/undangan/tok123'), findsOneWidget);

    // The test binding has no clipboard, so the copy call would never return.
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (_) async => null);
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await tester.tap(find.byTooltip('Salin tautan'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: find.byType(InviteViewerSheet), matching: find.text('Tautan undangan disalin')),
      findsOneWidget,
    );

    await tester.tap(find.text('Matikan tautan'));
    await tester.pumpAndSettle();
    expect(trips.linkDisabled, isTrue);
    expect(find.text('Buat tautan undangan'), findsOneWidget);
  });
}
