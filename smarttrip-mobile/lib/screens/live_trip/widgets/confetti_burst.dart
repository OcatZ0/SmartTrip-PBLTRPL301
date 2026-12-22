import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Confetti shot once from both sides of the screen; taps go through it.
/// Shows nothing when the phone asks for less motion.
class ConfettiBurst extends StatefulWidget {
  const ConfettiBurst({super.key});

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<ConfettiBurst> with SingleTickerProviderStateMixin {
  static const _pieceCount = 110;

  late final _controller = AnimationController(vsync: this, duration: _ConfettiPainter.duration);
  late final List<_Piece> _pieces;

  @override
  void initState() {
    super.initState();
    final random = Random();
    _pieces = [for (var i = 0; i < _pieceCount; i++) _Piece.random(random, fromLeft: i.isEven)];
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!MediaQuery.disableAnimationsOf(context) && _controller.isDismissed) _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(child: CustomPaint(painter: _ConfettiPainter(_controller, _pieces))),
    );
  }
}

/// One piece; speeds are in screen widths and heights per second.
class _Piece {
  _Piece.random(Random random, {required this.fromLeft})
    : delay = random.nextDouble() * 0.25,
      speedX = 0.15 + random.nextDouble() * 0.75,
      speedY = 0.75 + random.nextDouble() * 0.7,
      size = 6 + random.nextDouble() * 6,
      spin = (random.nextDouble() - 0.5) * 14,
      flip = 4 + random.nextDouble() * 8,
      isRound = random.nextInt(4) == 0,
      color = _colors[random.nextInt(_colors.length)];

  static const _colors = [
    AppColors.sun400,
    AppColors.sun400,
    AppColors.sea600,
    Color(0xFF16A34A),
    Color(0xFFE11D48),
    Color(0xFF7C3AED),
  ];

  final bool fromLeft;
  final double delay;
  final double speedX;
  final double speedY;
  final double size;
  final double spin;
  final double flip;
  final bool isRound;
  final Color color;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.progress, this.pieces) : super(repaint: progress);

  static const duration = Duration(milliseconds: 2600);
  static const _gravity = 1.5;
  static const _startHeight = 0.62;

  final Animation<double> progress;
  final List<_Piece> pieces;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress.isDismissed || progress.isCompleted) return;

    final seconds = progress.value * duration.inMilliseconds / 1000;
    final fade = ((1 - progress.value) / 0.25).clamp(0.0, 1.0);
    final paint = Paint();

    for (final piece in pieces) {
      final time = seconds - piece.delay;
      if (time <= 0) continue;

      // Air slows the sideways flight; gravity brings the piece back down.
      final travelled = piece.speedX * (1 - exp(-1.6 * time)) / 1.6 * size.width;
      final x = piece.fromLeft ? travelled : size.width - travelled;
      final y = (_startHeight - piece.speedY * time + _gravity * time * time / 2) * size.height;
      if (y > size.height + piece.size) continue;

      paint.color = piece.color.withValues(alpha: fade);
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(piece.spin * time)
        ..scale(1, cos(piece.flip * time));
      if (piece.isRound) {
        canvas.drawCircle(Offset.zero, piece.size / 2, paint);
      } else {
        canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: piece.size, height: piece.size * 0.6), paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) => oldDelegate.pieces != pieces;
}
