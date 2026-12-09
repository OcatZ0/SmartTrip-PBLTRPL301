import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../core/theme/app_colors.dart';

/// Pinned sliver: Barelang panorama with the page eyebrow and title, like the
/// catalog, and [bottom] (tabs, a search field) floating over its bottom edge.
/// Scrolling down shrinks the panorama into a navy bar that keeps [bottom].
class PanoramaHeader extends StatelessWidget {
  const PanoramaHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.bottom,
    required this.bottomHeight,
  });

  final String eyebrow;
  final String title;
  final Widget bottom;
  final double bottomHeight;

  @override
  Widget build(BuildContext context) {
    return SliverPersistentHeader(
      pinned: true,
      delegate: _PanoramaHeaderDelegate(
        topInset: MediaQuery.paddingOf(context).top,
        eyebrow: eyebrow,
        title: title,
        bottom: bottom,
        bottomHeight: bottomHeight,
      ),
    );
  }
}

class _PanoramaHeaderDelegate extends SliverPersistentHeaderDelegate {
  _PanoramaHeaderDelegate({
    required this.topInset,
    required this.eyebrow,
    required this.title,
    required this.bottom,
    required this.bottomHeight,
  });

  static const _panoramaHeight = 132.0;
  static const _bottomOverlap = 30.0;
  static const _barPadding = 8.0;

  final double topInset;
  final String eyebrow;
  final String title;
  final Widget bottom;
  final double bottomHeight;

  @override
  double get maxExtent => topInset + _panoramaHeight + _bottomOverlap;

  @override
  double get minExtent => topInset + _barPadding * 2 + bottomHeight;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final t = (shrinkOffset / (maxExtent - minExtent)).clamp(0.0, 1.0);
    double lerp(double a, double b) => a + (b - a) * t;

    final panorama = lerp(topInset + _panoramaHeight, minExtent);
    final bottomTop = lerp(maxExtent - bottomHeight, topInset + _barPadding);
    final titleOpacity = (1 - t * 2).clamp(0.0, 1.0);

    return KeepPageStill(
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: panorama,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const ColoredBox(color: AppColors.navy900),
                Opacity(
                  opacity: 1 - t * 0.85,
                  child: SvgPicture.asset(
                    'assets/images/login_panorama.svg',
                    fit: BoxFit.cover,
                    alignment: Alignment.bottomCenter,
                  ),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x8C0A2440), Color(0x000A2440)],
                      stops: [0, 0.75],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: topInset + 18 - shrinkOffset * 0.4,
            left: 16,
            right: 16,
            child: IgnorePointer(
              child: Opacity(
                opacity: titleOpacity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      eyebrow,
                      style: appText(11, FontWeight.w700, AppColors.sun400, height: 16, letterSpacing: 0.88),
                    ),
                    const SizedBox(height: 4),
                    Text(title, style: appText(24, FontWeight.w800, Colors.white, height: 30, letterSpacing: -0.48)),
                  ],
                ),
              ),
            ),
          ),
          Positioned(left: 16, right: 16, top: bottomTop, height: bottomHeight, child: bottom),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(_PanoramaHeaderDelegate old) => true;
}

/// For a pinned header, which is always on screen already. Without this,
/// focusing a search field in it asks the page to scroll its caret into view
/// and the list jumps far down.
class KeepPageStill extends SingleChildRenderObjectWidget {
  const KeepPageStill({super.key, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderKeepPageStill();
}

class _RenderKeepPageStill extends RenderProxyBox {
  @override
  void showOnScreen({
    RenderObject? descendant,
    Rect? rect,
    Duration duration = Duration.zero,
    Curve curve = Curves.ease,
  }) {}
}
