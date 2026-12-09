import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'cyber_colors.dart';

class CrtScanlineOverlay extends StatelessWidget {
  const CrtScanlineOverlay({
    super.key,
    required this.child,
    this.intensity = 0.045,
  });

  final Widget child;
  final double intensity;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion || intensity <= 0) return child;

    return Stack(
      fit: StackFit.passthrough,
      children: [
        child,
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(painter: _CrtPainter(intensity: intensity)),
            ),
          ),
        ),
      ],
    );
  }
}

class _CrtPainter extends CustomPainter {
  _CrtPainter({required this.intensity});

  final double intensity;

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = Colors.black.withValues(alpha: intensity)
      ..strokeWidth = 1;

    for (double y = 0; y < size.height; y += 4) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }

    final rand = math.Random(2026);
    final grainPaint = Paint()
      ..color = CyberColors.electricCyan.withValues(alpha: intensity * 0.35);

    const step = 28.0;
    for (double x = 0; x < size.width; x += step) {
      for (double y = 0; y < size.height; y += step) {
        final dx = x + rand.nextDouble() * step;
        final dy = y + rand.nextDouble() * step;
        canvas.drawRect(Rect.fromLTWH(dx, dy, 1.2, 1.2), grainPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CrtPainter oldDelegate) =>
      oldDelegate.intensity != intensity;
}
