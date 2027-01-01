import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../styles/app_colors.dart';

/// A light running around a rounded border, [progress] of the way round.
class GlowBorderPainter extends CustomPainter {
  const GlowBorderPainter({required this.progress, required this.reduced});

  final double progress;
  final bool reduced;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final radius = 30.r;
    final borderPath = Path()
      ..addRRect(
        RRect.fromRectAndRadius(rect.deflate(1.5.w), Radius.circular(radius)),
      );
    final basePaint = Paint()
      ..color = AppColors.white.withValues(alpha: .16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2.w;
    canvas.drawPath(borderPath, basePaint);

    final shader = SweepGradient(
      transform: GradientRotation(reduced ? 0 : progress * math.pi * 2),
      colors: const [
        Colors.transparent,
        AppColors.accentGold,
        AppColors.brandRed,
        Colors.transparent,
      ],
      stops: const [0, .32, .55, 1],
    ).createShader(rect);
    final paint = Paint()
      ..shader = shader
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4.w
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.deflate(1.2.w), Radius.circular(radius)),
      paint,
    );

    if (!reduced) {
      final metric = borderPath.computeMetrics().first;
      final point = metric
          .getTangentForOffset(metric.length * progress)!
          .position;
      for (var index = 8; index >= 1; index--) {
        final trailProgress = (progress - index * .004).remainder(1.0);
        final trailOffset =
            (trailProgress < 0 ? trailProgress + 1 : trailProgress) *
            metric.length;
        final trailPoint = metric.getTangentForOffset(trailOffset)!.position;
        final tailPaint = Paint()
          ..color = AppColors.accentGold.withValues(
            alpha: .44 * (1 - index / 9),
          )
          ..maskFilter = MaskFilter.blur(
            BlurStyle.normal,
            (4.2 - index * .35).r,
          );
        canvas.drawCircle(trailPoint, (6.8 - index * .48).r, tailPaint);
      }

      final glow = Paint()
        ..shader = const RadialGradient(
          colors: [AppColors.white, AppColors.accentGold, Colors.transparent],
        ).createShader(Rect.fromCircle(center: point, radius: 13.r))
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 4.r);
      canvas.drawCircle(point, 9.r, glow);

      final core = Paint()..color = AppColors.white;
      canvas.drawCircle(point, 2.2.r, core);
    }
  }

  @override
  bool shouldRepaint(covariant GlowBorderPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.reduced != reduced;
}
