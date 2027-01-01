import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/styles/app_colors.dart';

class SquadPromoCouponPerforationWidget extends StatelessWidget {
  const SquadPromoCouponPerforationWidget({
    required this.height,
    required this.horizontalMargin,
    super.key,
  });

  final double height;
  final double horizontalMargin;

  @override
  Widget build(BuildContext context) => Container(
    width: 7.r,
    height: height,
    margin: EdgeInsetsDirectional.symmetric(horizontal: horizontalMargin),
    child: CustomPaint(
      painter: _CouponPerforationPainter(
        color: AppColors.white.withValues(alpha: .78),
        dotRadius: 1.5.r,
        endRadius: 2.1.r,
      ),
    ),
  );
}

class _CouponPerforationPainter extends CustomPainter {
  const _CouponPerforationPainter({
    required this.color,
    required this.dotRadius,
    required this.endRadius,
  });

  final Color color;
  final double dotRadius;
  final double endRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final dotPaint = Paint()..color = color;
    canvas.drawCircle(Offset(centerX, endRadius), endRadius, dotPaint);
    canvas.drawCircle(
      Offset(centerX, size.height - endRadius),
      endRadius,
      dotPaint,
    );

    for (final progress in const [.3, .5, .7]) {
      canvas.drawCircle(
        Offset(centerX, size.height * progress),
        dotRadius,
        dotPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CouponPerforationPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.dotRadius != dotRadius ||
      oldDelegate.endRadius != endRadius;
}
