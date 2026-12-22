import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/saved_trip.dart';
import '../../../models/trip.dart' show tripTitle;
import '../../../widgets/place_photo.dart';
import '../../trip/widgets/trip_actions.dart';

/// One saved trip: a mosaic of up to four of its places' photos with the
/// status on top, then the title, the facts and the trip's next action.
class TripCard extends ConsumerWidget {
  const TripCard({super.key, required this.trip});

  final TripModel trip;

  static const _radius = 20.0;

  void _open(BuildContext context) {
    // An ongoing trip opens the itinerary too, so its menu (PDF, invite) stays
    // reachable; the "Lihat Live Map" button below goes straight to the map.
    switch (trip.status) {
      case TripStatus.berlangsung:
      case TripStatus.akanDatang:
      case TripStatus.selesai:
        context.push(AppRoutes.trip(trip.id));
      case TripStatus.draft:
        context.push(AppRoutes.tripPreferences(trip.id));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(_radius),
          boxShadow: AppColors.cardShadow,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(_radius),
            onTap: () => _open(context),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(_radius),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _PhotoHeader(
                    trip: trip,
                    onEdit: () => context.push(AppRoutes.tripEdit(trip.id)),
                    onDelete: () => confirmDeleteTrip(context, ref, tripsId: trip.id, title: tripTitle(trip.title, AppLocalizations.of(context))),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                    child: _Body(trip: trip),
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

/// The photo mosaic with the status badge and the day pill on top.
class _PhotoHeader extends StatelessWidget {
  const _PhotoHeader({required this.trip, required this.onEdit, required this.onDelete});

  final TripModel trip;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  static const _height = 148.0;

  @override
  Widget build(BuildContext context) {
    final photos = trip.photoUrls.take(4).toList();
    final hiddenPlaces = trip.numDestinations - photos.length;

    return SizedBox(
      height: _height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          photos.isEmpty ? const _NoPhoto() : _Mosaic(photos: photos, morePlaces: hiddenPlaces),
          // Darkens the top so the badges read on any photo.
          const IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x800A2440), Color(0x000A2440)],
                  stops: [0, 0.6],
                ),
              ),
            ),
          ),
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Row(
              children: [
                _StatusBadge(status: trip.status),
                const Spacer(),
                _GlassPill(text: _dayLabel(AppLocalizations.of(context))),
                // F011: edit or delete the trip without opening it.
                PopupMenuButton<String>(
                  tooltip: AppLocalizations.of(context).tripMenuManage,
                  icon: const Icon(Icons.more_vert_rounded, color: Colors.white),
                  padding: EdgeInsets.zero,
                  color: Colors.white,
                  onSelected: (value) => value == 'edit' ? onEdit() : onDelete(),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  itemBuilder: (menuContext) => [
                    tripMenuItem(menuContext, 'edit', Icons.edit_outlined, AppLocalizations.of(context).tripMenuEdit),
                    tripMenuItem(
                      menuContext,
                      'delete',
                      Icons.delete_outline_rounded,
                      AppLocalizations.of(context).tripMenuDelete,
                      destructive: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _dayLabel(AppLocalizations l10n) => switch (trip.status) {
        TripStatus.berlangsung => l10n.tripCardDayOf(trip.currentDay, trip.numDays),
        TripStatus.draft => l10n.tripCardUnscheduled,
        _ => l10n.tripCardDays(trip.numDays),
      };
}

/// 1 photo: full width. 2: side by side. 3: one large, two stacked.
/// 4: a 2x2 grid. The last tile says how many places are not shown.
class _Mosaic extends StatelessWidget {
  const _Mosaic({required this.photos, required this.morePlaces});

  final List<String> photos;
  final int morePlaces;

  static const _gap = 2.0;

  @override
  Widget build(BuildContext context) {
    Widget tile(int index) {
      final isLast = index == photos.length - 1;
      return Stack(
        fit: StackFit.expand,
        children: [
          PlacePhoto(url: photos[index]),
          if (isLast && morePlaces > 0)
            ColoredBox(
              color: const Color(0x8C0A2440),
              child: Center(
                child: Text('+$morePlaces', style: appText(18, FontWeight.w800, Colors.white)),
              ),
            ),
        ],
      );
    }

    Widget column(List<Widget> children) => Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(height: _gap),
              Expanded(child: children[i]),
            ],
          ],
        );

    Widget row(List<Widget> children, {List<int>? flex}) => Row(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(width: _gap),
              Expanded(flex: flex?[i] ?? 1, child: children[i]),
            ],
          ],
        );

    return switch (photos.length) {
      1 => tile(0),
      2 => row([tile(0), tile(1)]),
      3 => row([tile(0), column([tile(1), tile(2)])], flex: [3, 2]),
      _ => column([
          row([tile(0), tile(1)]),
          row([tile(2), tile(3)]),
        ]),
    };
  }
}

/// No place photo yet (a new draft): the brand navy with a suitcase.
class _NoPhoto extends StatelessWidget {
  const _NoPhoto();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: AppColors.primary),
      child: Center(
        child: Icon(Icons.luggage_outlined, size: 40, color: Colors.white.withValues(alpha: 0.5)),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final TripStatus status;

  @override
  Widget build(BuildContext context) {
    final (Widget icon, Color color) = switch (status) {
      TripStatus.berlangsung => (const _LiveDot(), const Color(0xFFD92D20)),
      TripStatus.akanDatang => (const Icon(Icons.event_rounded, size: 13, color: AppColors.sea600), AppColors.sea600),
      TripStatus.selesai => (const Icon(Icons.check_circle_rounded, size: 13, color: Color(0xFF1D7A55)), const Color(0xFF1D7A55)),
      TripStatus.draft => (const Icon(Icons.edit_note_rounded, size: 15, color: AppColors.inkMuted), AppColors.inkMuted),
    };

    return Container(
      height: 26,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          icon,
          const SizedBox(width: 5),
          Text(
            status == TripStatus.berlangsung
                ? AppLocalizations.of(context).tripCardLive
                : tripStatusLabel(AppLocalizations.of(context), status),
            style: appText(11, FontWeight.w700, color),
          ),
        ],
      ),
    );
  }
}

/// A red dot that softly pulses: the trip is live.
class _LiveDot extends StatefulWidget {
  const _LiveDot();

  @override
  State<_LiveDot> createState() => _LiveDotState();
}

class _LiveDotState extends State<_LiveDot> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(begin: 0.35, end: 1.0).animate(_pulse),
      child: const DecoratedBox(
        decoration: BoxDecoration(color: Color(0xFFD92D20), shape: BoxShape.circle),
        child: SizedBox(width: 7, height: 7),
      ),
    );
  }
}

class _GlassPill extends StatelessWidget {
  const _GlassPill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 26,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0x8C0A2440),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: Text(text, style: appText(11, FontWeight.w700, Colors.white)),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.trip});

  final TripModel trip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tripTitle(trip.title, l10n),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: appText(16, FontWeight.w800, AppColors.ink, height: 22, letterSpacing: -0.2),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          children: [
            _Fact(icon: Icons.calendar_today_rounded, text: _dateRange(context)),
            if (trip.status == TripStatus.draft)
              _Fact(icon: Icons.favorite_border_rounded, text: l10n.tripCardWishlistCount(trip.wishlistCount))
            else
              _Fact(icon: Icons.place_outlined, text: l10n.tripCardPlaces(trip.numDestinations)),
          ],
        ),
        if (trip.status == TripStatus.berlangsung) ...[
          const SizedBox(height: 14),
          _Progress(trip: trip),
        ],
        const SizedBox(height: 14),
        const Divider(height: 1, color: AppColors.field),
        const SizedBox(height: 12),
        _Footer(trip: trip),
      ],
    );
  }
}

/// "12–14 Sep 2026", "30 Sep – 2 Okt 2026" or "12 Sep 2026".
extension on _Body {
  String _dateRange(BuildContext context) {
    final start = trip.startDate;
    final end = trip.endDate;
    if (start == null || end == null) return AppLocalizations.of(context).tripCardNoDates;

    final language = Localizations.localeOf(context).languageCode;
    final full = DateFormat('d MMM y', language);
    if (start == end) return full.format(start);
    if (start.year == end.year && start.month == end.month) {
      return '${start.day}–${full.format(end)}';
    }
    final dayMonth = start.year == end.year ? DateFormat('d MMM', language) : full;
    return '${dayMonth.format(start)} – ${full.format(end)}';
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.inkMuted),
        const SizedBox(width: 4),
        Text(text, style: appText(12, FontWeight.w500, AppColors.inkMuted)),
      ],
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.trip});

  final TripModel trip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fraction = trip.numDestinations > 0 ? (trip.visitedCount / trip.numDestinations).clamp(0.0, 1.0) : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(l10n.tripCardProgress, style: appText(12, FontWeight.w600, AppColors.inkMuted)),
            const Spacer(),
            Text(
              l10n.tripCardVisited(trip.visitedCount, trip.numDestinations),
              style: appText(12, FontWeight.w700, AppColors.ink),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: fraction,
            minHeight: 6,
            backgroundColor: AppColors.field,
            valueColor: const AlwaysStoppedAnimation(AppColors.sun400),
          ),
        ),
      ],
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.trip});

  final TripModel trip;

  /// The live map answers with the next day once its day is done.
  Future<void> _open(BuildContext context, String route) async {
    final router = GoRouter.of(context);
    final nextDay = await router.push<int>(route);
    if (nextDay != null) router.push(AppRoutes.tripDay(trip.id, nextDay));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (String label, String value, String? total, String action, String route) = switch (trip.status) {
      TripStatus.berlangsung => (
          l10n.tripCardSpent,
          trip.budgetSpentLabel,
          trip.budgetTotalLabel,
          l10n.tripCardOpenLiveMap,
          AppRoutes.liveMap(trip.id, trip.currentDay),
        ),
      TripStatus.akanDatang => (
          l10n.tripCardBudget,
          trip.budgetTotalLabel,
          null,
          l10n.tripCardSeeDetail,
          AppRoutes.trip(trip.id),
        ),
      TripStatus.selesai => (l10n.tripCardSpent, trip.budgetSpentLabel, null, l10n.tripCardReview, AppRoutes.trip(trip.id)),
      TripStatus.draft => (
          l10n.tripCardNextStep,
          l10n.tripCardSetPreferences,
          null,
          l10n.tripCardContinue,
          AppRoutes.tripPreferences(trip.id),
        ),
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: appText(11, FontWeight.w600, AppColors.inkMuted)),
              const SizedBox(height: 2),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: value, style: appText(14, FontWeight.w800, AppColors.ink)),
                    if (total != null) TextSpan(text: ' / $total', style: appText(12, FontWeight.w500, AppColors.inkMuted)),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Material(
          color: AppColors.field,
          shape: const StadiumBorder(),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: () => _open(context, route),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(action, style: appText(12, FontWeight.w700, AppColors.link)),
                  const SizedBox(width: 4),
                  const Icon(Icons.arrow_forward_rounded, size: 14, color: AppColors.link),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

String tripStatusLabel(AppLocalizations l10n, TripStatus status) => switch (status) {
      TripStatus.berlangsung => l10n.tripStatusOngoing,
      TripStatus.akanDatang => l10n.tripStatusUpcoming,
      TripStatus.selesai => l10n.tripStatusDone,
      TripStatus.draft => l10n.tripStatusDraft,
    };
