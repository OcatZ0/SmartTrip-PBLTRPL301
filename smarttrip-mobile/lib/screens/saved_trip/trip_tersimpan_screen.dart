import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/error/trip_error_message.dart';
import '../../core/router/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../models/saved_trip.dart';
import '../../services/trip_service.dart';
import '../../widgets/app_bottom_bar.dart';
import '../../widgets/horizontal_swipe.dart';
import '../../widgets/tab_entrance.dart';
import '../../widgets/panorama_header.dart';
import '../../widgets/load_error_view.dart';
import 'widgets/shared_trips_view.dart';
import 'widgets/trip_card.dart';

/// The user's own trips from `GET /api/trips`; fetched again each time the
/// page opens and on pull to refresh.
final savedTripsProvider = FutureProvider.autoDispose<List<TripModel>>((ref) {
  return ref.watch(tripServiceProvider).fetchSavedTrips();
});

class TripTersimpanScreen extends ConsumerStatefulWidget {
  const TripTersimpanScreen({super.key});

  @override
  ConsumerState<TripTersimpanScreen> createState() => _TripTersimpanScreenState();
}

class _TripTersimpanScreenState extends ConsumerState<TripTersimpanScreen> {
  TripStatus _activeTab = TripStatus.berlangsung;

  /// Until the user picks a tab, the page opens on the first one that has trips.
  bool _tabPicked = false;

  /// The "Dibagikan" tab: trips others shared with the user (F016).
  bool _sharedTab = false;

  static const _tabIcons = {
    TripStatus.berlangsung: Icons.near_me_rounded,
    TripStatus.akanDatang: Icons.event_rounded,
    TripStatus.selesai: Icons.task_alt_rounded,
    TripStatus.draft: Icons.edit_note_rounded,
  };

  static const _tabs = [TripStatus.berlangsung, TripStatus.akanDatang, TripStatus.selesai, TripStatus.draft];

  // Peta tab -> halaman utama agar dapat dipanggil otomatis.
  void _selectTab(AppTab tab) {
    switch (tab) {
      case AppTab.home:
        context.go(AppRoutes.catalog);
      case AppTab.wishlist:
        context.go(AppRoutes.wishlist);
      case AppTab.trips:
        break; // Sudah berada di halaman Trip Saya.
      case AppTab.profile:
        context.go(AppRoutes.profile);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tripsState = ref.watch(savedTripsProvider);
    final sharedCount = ref.watch(sharedTripsProvider).valueOrNull?.length ?? 0;
    final allTrips = tripsState.valueOrNull ?? const <TripModel>[];
    final activeTab = _tabPicked ? _activeTab : _firstTabWithTrips(allTrips);
    final trips = allTrips.where((trip) => trip.status == activeTab).toList();
    final bottomSpace = AppBottomBar.barHeight + AppBottomBar.fabRise + 16 + MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: TabEntrance(
        child: HorizontalSwipe(
          onSwipe: (step) => AppBottomBar.swipe(AppTab.trips, step, _selectTab),
          child: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () =>
                _sharedTab ? ref.refresh(sharedTripsProvider.future) : ref.refresh(savedTripsProvider.future),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
              slivers: [
                PanoramaHeader(
                  eyebrow: l10n.savedTripsEyebrow,
                  title: l10n.savedTripsTitle,
                  bottom: _buildTabBar(l10n, allTrips, activeTab, sharedCount),
                  bottomHeight: 62,
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 18)),
                if (_sharedTab)
                  SliverPadding(
                    padding: EdgeInsets.only(bottom: bottomSpace),
                    sliver: const SliverToBoxAdapter(child: SharedTripsView()),
                  )
                else if (tripsState.isLoading && !tripsState.hasValue)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
                  )
                else if (tripsState.hasError && !tripsState.hasValue)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: LoadErrorView(
                      message: tripErrorMessage(tripsState.error!, l10n),
                      onRetry: () => ref.invalidate(savedTripsProvider),
                    ),
                  )
                else if (trips.isEmpty)
                  SliverFillRemaining(hasScrollBody: false, child: _buildEmptyState(l10n, activeTab, hasTrips: allTrips.isNotEmpty))
                else
                  SliverPadding(
                    padding: EdgeInsets.only(bottom: bottomSpace),
                    sliver: SliverList.builder(
                      itemCount: trips.length,
                      itemBuilder: (_, i) => TripCard(trip: trips[i]),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),

      // ── Bottom Navigation Bar (shared AppBottomBar) ─────────────────────────
      bottomNavigationBar: AppBottomBar(
        current: AppTab.trips,
        onSelect: _selectTab,
        onCreateTrip: () => context.push(AppRoutes.newTrip),
        labels: {
          AppTab.home: l10n.navHome,
          AppTab.wishlist: l10n.navWishlist,
          AppTab.trips: l10n.navTrips,
          AppTab.profile: l10n.navProfile,
        },
        createLabel: l10n.catalogCreateTrip,
      ),
    );
  }

  TripStatus _firstTabWithTrips(List<TripModel> trips) {
    for (final status in _tabs) {
      if (trips.any((trip) => trip.status == status)) return status;
    }
    return TripStatus.berlangsung;
  }

  // ── Status tabs: four equal segments on a white bar over the header ─────
  // An icon with the count as a small badge above a short label, so all
  // five (four statuses + Dibagikan) fit on a phone without scrolling.
  Widget _buildTabBar(AppLocalizations l10n, List<TripModel> trips, TripStatus activeTab, int sharedCount) {
    return Container(
      height: 62,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppColors.floatShadow,
      ),
      child: Row(
        children: [
          for (final status in _tabs)
            Expanded(
              child: _StatusTab(
                icon: _tabIcons[status]!,
                label: tripStatusLabel(l10n, status),
                count: trips.where((trip) => trip.status == status).length,
                isActive: !_sharedTab && status == activeTab,
                onTap: () => setState(() {
                  _activeTab = status;
                  _tabPicked = true;
                  _sharedTab = false;
                }),
              ),
            ),
          Expanded(
            child: _StatusTab(
              icon: Icons.group_rounded,
              label: l10n.savedTripsShared,
              count: sharedCount,
              isActive: _sharedTab,
              onTap: () => setState(() => _sharedTab = true),
            ),
          ),
        ],
      ),
    );
  }

  // ── Empty State ───────────────────────────────────────────────────────────
  Widget _buildEmptyState(AppLocalizations l10n, TripStatus activeTab, {required bool hasTrips}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(40, 24, 40, 140),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(color: AppColors.field, shape: BoxShape.circle),
            child: const Icon(Icons.luggage_outlined, size: 44, color: AppColors.sea600),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.savedTripsEmptyTitle(tripStatusLabel(l10n, activeTab).toLowerCase()),
            textAlign: TextAlign.center,
            style: appText(16, FontWeight.w800, AppColors.ink),
          ),
          const SizedBox(height: 6),
          Text(
            hasTrips ? l10n.savedTripsEmptyOtherBody : l10n.savedTripsEmptyBody,
            textAlign: TextAlign.center,
            style: appText(13, FontWeight.w500, AppColors.inkMuted),
          ),
        ],
      ),
    );
  }
}

class _StatusTab extends StatelessWidget {
  const _StatusTab({
    required this.icon,
    required this.label,
    required this.count,
    required this.isActive,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final int count;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = isActive ? Colors.white : AppColors.inkMuted;

    return Semantics(
      selected: isActive,
      button: true,
      label: AppLocalizations.of(context).savedTripsTabSemantics(label, count),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            decoration: BoxDecoration(
              color: isActive ? AppColors.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
            ),
            child: ExcludeSemantics(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Icon(icon, size: 20, color: isActive ? AppColors.sun400 : AppColors.inkMuted),
                      if (count > 0)
                        Positioned(
                          top: -4,
                          right: -9,
                          child: Container(
                            constraints: const BoxConstraints(minWidth: 15),
                            height: 15,
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isActive ? AppColors.sun400 : AppColors.field,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: isActive ? AppColors.primary : Colors.white, width: 1.5),
                            ),
                            child: Text(
                              '$count',
                              style: appText(9, FontWeight.w800, isActive ? AppColors.primary : AppColors.inkMuted),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: appText(11, FontWeight.w700, foreground, height: 14),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
