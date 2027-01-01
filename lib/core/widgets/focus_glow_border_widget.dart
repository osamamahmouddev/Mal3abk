import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../animations/app_animations.dart';
import '../styles/app_colors.dart';

class FocusGlowBorderWidget extends StatefulWidget {
  const FocusGlowBorderWidget({
    required this.child,
    this.borderRadius = 30,
    super.key,
  });

  final Widget child;
  final double borderRadius;

  @override
  State<FocusGlowBorderWidget> createState() => _FocusGlowBorderWidgetState();
}

class _FocusGlowBorderWidgetState extends State<FocusGlowBorderWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;
  bool? reduceMotion;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = AppAnimations.isReduced(context);
    if (reduced == reduceMotion) return;
    reduceMotion = reduced;
    if (reduced) {
      controller.stop();
      controller.value = 0;
    } else {
      controller.repeat();
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) => CustomPaint(
        foregroundPainter: _FocusGlowBorderPainter(
          progress: controller.value,
          reduced: reduceMotion ?? false,
          borderRadius: widget.borderRadius.r,
        ),
        child: child,
      ),
      child: widget.child,
    );
  }
}

class _FocusGlowBorderPainter extends CustomPainter {
  const _FocusGlowBorderPainter({
    required this.progress,
    required this.reduced,
    required this.borderRadius,
  });

  final double progress;
  final bool reduced;
  final double borderRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final borderPath = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          rect.deflate(1.5.w),
          Radius.circular(borderRadius),
        ),
      );
    final basePaint = Paint()
      ..color = AppColors.white.withValues(alpha: .16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2.w;
    canvas.drawPath(borderPath, basePaint);

    final shader = SweepGradient(
      transform: GradientRotation(reduced ? 0 : progress * math.pi * 2),
      colors: [
        Colors.transparent,
        AppColors.focusGlowLead,
        AppColors.focusGlowTrail,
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
      RRect.fromRectAndRadius(
        rect.deflate(1.2.w),
        Radius.circular(borderRadius),
      ),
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
          ..color = AppColors.focusGlowLead.withValues(
            alpha: .44 * (1 - index / 9),
          )
          ..maskFilter = MaskFilter.blur(
            BlurStyle.normal,
            (4.2 - index * .35).r,
          );
        canvas.drawCircle(trailPoint, (6.8 - index * .48).r, tailPaint);
      }

      final glow = Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.white,
            AppColors.focusGlowTrail,
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: point, radius: 13.r))
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 4.r);
      canvas.drawCircle(point, 9.r, glow);

      final core = Paint()..color = AppColors.white;
      canvas.drawCircle(point, 2.2.r, core);
    }
  }

  @override
  bool shouldRepaint(covariant _FocusGlowBorderPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.reduced != reduced ||
      oldDelegate.borderRadius != borderRadius;
}
