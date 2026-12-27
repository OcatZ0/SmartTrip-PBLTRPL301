import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../screens/auth/forgot_password_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/register_screen.dart';
import '../../screens/auth/widgets/auth_layout.dart';
import '../../screens/catalog/catalog_screen.dart';
import '../../screens/catalog/place_detail_screen.dart';
import '../../screens/live_trip/live_map_screen.dart';
import '../../screens/onboarding/onboarding_screen.dart';
import '../../screens/profile/profile_screen.dart';
import '../../screens/saved_trip/join_invite_screen.dart';
import '../../screens/saved_trip/trip_tersimpan_screen.dart';
import '../../screens/splash/splash_screen.dart';
import '../../screens/trip/generate_itinerary_screen.dart';
import '../../screens/trip/itinerary_screen.dart';
import '../../screens/trip/trip_hotel_screen.dart';
import '../../screens/trip/trip_preferences_screen.dart';
import '../../screens/trip/trip_setup_screen.dart';
import '../../screens/trip/wishlist_step_screen.dart';
import '../../screens/wishlist/wishlist_screen.dart';
import '../auth/session_controller.dart';
import 'app_routes.dart';
import 'page_transitions.dart';

class _SessionRefreshListenable extends ChangeNotifier {
  void refresh() => notifyListeners();
}

final routerProvider = Provider<GoRouter>((ref) {
  final refreshListenable = _SessionRefreshListenable();
  ref.onDispose(refreshListenable.dispose);
  ref.listen(sessionControllerProvider, (_, __) => refreshListenable.refresh());
  ref.listen(splashFinishedProvider, (_, __) => refreshListenable.refresh());

  final router = GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refreshListenable,
    redirect: (context, state) {
      final session = ref.read(sessionControllerProvider);
      final location = state.matchedLocation;
      // A link opened from outside (invite link) waits through the splash
      // and login in `from`, then opens.
      final from = state.uri.queryParameters['from'];
      String carrying(String target, String link) =>
          Uri(path: target, queryParameters: {'from': link}).toString();

      if (session.isLoading) {
        if (location == AppRoutes.splash) return null;
        return AppRoutes.isInvite(location) ? carrying(AppRoutes.splash, location) : AppRoutes.splash;
      }

      // The stored login could not be checked (offline, server down): wait
      // on the splash, which offers a retry.
      if (session.hasError) {
        return location == AppRoutes.splash ? null : AppRoutes.splash;
      }

      // Let the launch animation finish before leaving the splash.
      if (location == AppRoutes.splash && !ref.read(splashFinishedProvider)) {
        return null;
      }

      final isLoggedIn = session.valueOrNull != null;

      if (isLoggedIn) {
        // F009: a user without interests picks them first; an invite link
        // they opened waits in `from` and opens afterwards.
        final needsInterests = !session.requireValue!.hasInterests;
        final pending = from ?? (AppRoutes.isInvite(location) ? location : null);
        if (needsInterests && location != AppRoutes.onboarding) {
          return pending == null ? AppRoutes.onboarding : carrying(AppRoutes.onboarding, pending);
        }
        if (!needsInterests && location == AppRoutes.onboarding) {
          return pending != null && AppRoutes.isInvite(pending) ? pending : AppRoutes.catalog;
        }
        if (location == AppRoutes.onboarding) return null;

        final leavesGuestArea =
            location == AppRoutes.splash ||
            AppRoutes.guestOnlyPaths.contains(location);
        if (!leavesGuestArea) return null;
        return from != null && AppRoutes.isInvite(from) ? from : AppRoutes.catalog;
      }

      if (location == AppRoutes.splash) {
        return from != null && AppRoutes.isInvite(from) ? carrying(AppRoutes.login, from) : AppRoutes.login;
      }
      if (AppRoutes.isInvite(location)) return carrying(AppRoutes.login, location);
      if (!AppRoutes.isPublic(location)) return AppRoutes.login;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.catalog,
        pageBuilder: (context, state) =>
            PageTransitions.tab(state, const CatalogScreen()),
      ),
      GoRoute(
        path: '/places/:placesId',
        builder: (context, state) => PlaceDetailScreen(
          placesId: int.parse(state.pathParameters['placesId']!),
        ),
      ),
      GoRoute(
        path: AppRoutes.trips,
        pageBuilder: (context, state) =>
            PageTransitions.tab(state, const TripTersimpanScreen()),
      ),
      GoRoute(
        path: AppRoutes.wishlist,
        pageBuilder: (context, state) =>
            PageTransitions.tab(state, const WishlistScreen()),
      ),
      GoRoute(
        path: '/undangan/:token',
        builder: (context, state) => JoinInviteScreen(token: state.pathParameters['token']!),
      ),
      GoRoute(
        path: '/shared-trip/:tripsId',
        builder: (context, state) => ItineraryScreen(tripsId: _tripsId(state), readOnly: true),
      ),
      GoRoute(
        path: AppRoutes.login,
        pageBuilder: (context, state) => PageTransitions.softFade(
          state,
          const LoginScreen(),
          fillColor: AuthColors.navy900,
        ),
      ),
      GoRoute(
        path: AppRoutes.register,
        pageBuilder: (context, state) => PageTransitions.sharedAxis(
          state,
          const RegisterScreen(),
          fillColor: AuthColors.navy900,
        ),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        pageBuilder: (context, state) => PageTransitions.sharedAxis(
          state,
          const ForgotPasswordScreen(),
          fillColor: AuthColors.navy900,
        ),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        pageBuilder: (context, state) =>
            PageTransitions.sharedAxis(state, const OnboardingScreen()),
      ),

      // Declared before '/trips/:tripsId' so "new" is not read as an id.
      GoRoute(
        path: AppRoutes.newTrip,
        pageBuilder: (context, state) =>
            PageTransitions.sharedAxis(state, const TripSetupScreen()),
      ),
      GoRoute(
        path: '/trips/:tripsId',
        builder: (context, state) => ItineraryScreen(
          tripsId: _tripsId(state),
          initialDay: int.tryParse(state.uri.queryParameters['day'] ?? '') ?? 1,
        ),
        routes: [
          GoRoute(
            path: 'edit',
            pageBuilder: (context, state) => PageTransitions.sharedAxis(
              state,
              TripSetupScreen(editTripsId: _tripsId(state)),
            ),
          ),
          GoRoute(
            path: 'wishlist',
            pageBuilder: (context, state) => PageTransitions.sharedAxis(
              state,
              WishlistStepScreen(tripsId: _tripsId(state)),
            ),
          ),
          GoRoute(
            path: 'preferences',
            pageBuilder: (context, state) => PageTransitions.sharedAxis(
              state,
              TripPreferencesScreen(tripsId: _tripsId(state)),
            ),
          ),
          GoRoute(
            path: 'hotel',
            pageBuilder: (context, state) => PageTransitions.sharedAxis(
              state,
              TripHotelScreen(tripsId: _tripsId(state)),
            ),
          ),
          GoRoute(
            path: 'generate',
            pageBuilder: (context, state) => PageTransitions.sharedAxis(
              state,
              GenerateItineraryScreen(tripsId: _tripsId(state)),
            ),
          ),
          GoRoute(
            path: 'days/:dayNumber/map',
            builder: (context, state) => LiveMapScreen(
              tripsId: _tripsId(state),
              dayNumber: int.parse(state.pathParameters['dayNumber']!),
            ),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.profile,
        pageBuilder: (context, state) =>
            PageTransitions.tab(state, const ProfileScreen()),
      ),
    ],
  );

  // A page opened with push() (the profile from Home, or the login a guest
  // gets there instead) is outside the redirect above, so a session that
  // ends or starts on it is moved on from here.
  ref.listen(sessionControllerProvider, (_, session) {
    final top = router.routerDelegate.currentConfiguration.last;
    if (session.isLoading || session.hasError || top is! ImperativeRouteMatch) return;

    final location = top.matchedLocation;
    if (session.valueOrNull == null) {
      if (!AppRoutes.isPublic(location)) router.go(AppRoutes.login);
    } else if (AppRoutes.guestOnlyPaths.contains(location)) {
      router.go(AppRoutes.catalog);
    }
  });

  return router;
});

int _tripsId(GoRouterState state) =>
    int.parse(state.pathParameters['tripsId']!);
