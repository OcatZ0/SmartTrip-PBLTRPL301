import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

/// Rounded bottom bar of the trip screens, floating clear of every screen
/// edge.
class BottomActionBar extends StatelessWidget {
  const BottomActionBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: AppColors.floatShadow,
          ),
          child: child,
        ),
      ),
    );
  }
}
