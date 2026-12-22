import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';

/// Takes the tracking bar's place once every stop of the day is visited, with
/// the one next step. With [celebrate] it pops in and its check bounces.
class DayDoneCard extends StatefulWidget {
  const DayDoneCard({
    super.key,
    required this.dayNumber,
    required this.total,
    required this.celebrate,
    required this.actionLabel,
    required this.onAction,
  });

  final int dayNumber;
  final int total;
  final bool celebrate;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  State<DayDoneCard> createState() => _DayDoneCardState();
}

class _DayDoneCardState extends State<DayDoneCard> with SingleTickerProviderStateMixin {
  static const _badgeSize = 64.0;

  late final _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));
  late final _card = CurvedAnimation(parent: _controller, curve: const Interval(0, 0.35, curve: Curves.easeOutBack));
  late final _badge = CurvedAnimation(parent: _controller, curve: const Interval(0.12, 0.8, curve: Curves.elasticOut));
  late final _ring = CurvedAnimation(parent: _controller, curve: const Interval(0.25, 1, curve: Curves.easeOut));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_controller.isDismissed) return;
    if (widget.celebrate && !MediaQuery.disableAnimationsOf(context)) {
      _controller.forward();
    } else {
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _card.dispose();
    _badge.dispose();
    _ring.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return ScaleTransition(
      scale: Tween(begin: 0.85, end: 1.0).animate(_card),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(20)),
        child: Column(
          children: [
            _buildBadge(),
            const SizedBox(height: 16),
            Semantics(
              liveRegion: true,
              child: Text(
                l10n.liveMapDayDoneTitle,
                textAlign: TextAlign.center,
                style: appText(20, FontWeight.w800, Colors.white, height: 26),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.liveMapDayDoneBody(widget.total, widget.dayNumber),
              textAlign: TextAlign.center,
              style: appText(13, FontWeight.w500, Colors.white.withValues(alpha: 0.85), height: 19),
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 52,
              width: double.infinity,
              child: FilledButton(
                onPressed: widget.onAction,
                style: FilledButton.styleFrom(
                  elevation: 0,
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        widget.actionLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: appText(15, FontWeight.w700, AppColors.primary),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.arrow_forward_rounded, size: 18),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge() {
    return SizedBox.square(
      dimension: _badgeSize,
      child: Stack(
        clipBehavior: Clip.none,
        fit: StackFit.expand,
        children: [
          // The ring runs out from behind the check and is gone at the end.
          FadeTransition(
            opacity: Tween(begin: 0.6, end: 0.0).animate(_ring),
            child: ScaleTransition(
              scale: Tween(begin: 0.8, end: 2.0).animate(_ring),
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.fromBorderSide(BorderSide(color: AppColors.sun400, width: 3)),
                ),
              ),
            ),
          ),
          ScaleTransition(
            scale: _badge,
            child: const DecoratedBox(
              decoration: BoxDecoration(color: AppColors.sun400, shape: BoxShape.circle),
              child: Icon(Icons.check_rounded, size: 40, color: AppColors.navy900),
            ),
          ),
        ],
      ),
    );
  }
}
