import 'package:flutter/material.dart';

/// Slides a bottom bar tab's content in from the side it sits on. Only the
/// content moves: the tab route itself switches instantly (go() drops the old
/// tab at once) and every tab has the same bottom bar, so that stays still.
class TabEntrance extends StatefulWidget {
  const TabEntrance({super.key, required this.child});

  /// Set by the bottom bar before it switches: 1 to a tab on the right, -1 to
  /// the left. Read once by the arriving tab, so other ways in do not animate.
  static int step = 0;

  final Widget child;

  @override
  State<TabEntrance> createState() => _TabEntranceState();
}

class _TabEntranceState extends State<TabEntrance> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _offset;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    final step = TabEntrance.step;
    TabEntrance.step = 0;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
      value: step == 0 ? 1 : 0,
    );
    final curve = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    _offset = Tween(begin: Offset(0.25 * step, 0), end: Offset.zero).animate(curve);
    _opacity = curve;
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _offset, child: widget.child),
    );
  }
}
