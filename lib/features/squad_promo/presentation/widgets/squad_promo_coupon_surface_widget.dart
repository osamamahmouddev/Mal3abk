import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Paints the ticket body and its inward side notches as one continuous shape.
class SquadPromoCouponSurfaceWidget extends StatelessWidget {
  const SquadPromoCouponSurfaceWidget({
    required this.child,
    required this.colors,
    required this.borderColor,
    required this.shadowColor,
    required this.shadowElevation,
    required this.borderRadius,
    required this.notchRadius,
    super.key,
  });

  final Widget child;
  final List<Color> colors;
  final Color borderColor;
  final Color shadowColor;
  final double shadowElevation;
  final double borderRadius;
  final double notchRadius;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _CouponSurfacePainter(
      colors: colors,
      borderColor: borderColor,
      shadowColor: shadowColor,
      shadowElevation: shadowElevation,
      borderRadius: borderRadius,
      notchRadius: notchRadius,
    ),
    child: ClipPath(
      clipper: _CouponSurfaceClipper(
        borderRadius: borderRadius,
        notchRadius: notchRadius,
      ),
      child: child,
    ),
  );
}

class _CouponSurfacePainter extends CustomPainter {
  const _CouponSurfacePainter({
    required this.colors,
    required this.borderColor,
    required this.shadowColor,
    required this.shadowElevation,
    required this.borderRadius,
    required this.notchRadius,
  });

  final List<Color> colors;
  final Color borderColor;
  final Color shadowColor;
  final double shadowElevation;
  final double borderRadius;
  final double notchRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final path = _couponPath(size, borderRadius, notchRadius);
    final bounds = Offset.zero & size;
    if (shadowElevation > 0) {
      canvas.drawShadow(path, shadowColor, shadowElevation, false);
    }
    final fill = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: colors,
      ).createShader(bounds);
    canvas.drawPath(path, fill);

    final border = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawPath(path, border);
  }

  @override
  bool shouldRepaint(covariant _CouponSurfacePainter oldDelegate) =>
      !listEquals(oldDelegate.colors, colors) ||
      oldDelegate.borderColor != borderColor ||
      oldDelegate.shadowColor != shadowColor ||
      oldDelegate.shadowElevation != shadowElevation ||
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.notchRadius != notchRadius;
}

class _CouponSurfaceClipper extends CustomClipper<Path> {
  const _CouponSurfaceClipper({
    required this.borderRadius,
    required this.notchRadius,
  });

  final double borderRadius;
  final double notchRadius;

  @override
  Path getClip(Size size) => _couponPath(size, borderRadius, notchRadius);

  @override
  bool shouldReclip(covariant _CouponSurfaceClipper oldClipper) =>
      oldClipper.borderRadius != borderRadius ||
      oldClipper.notchRadius != notchRadius;
}

Path _couponPath(Size size, double borderRadius, double notchRadius) {
  final body = Path()
    ..addRRect(
      RRect.fromRectAndRadius(
        Offset.zero & size,
        Radius.circular(borderRadius),
      ),
    );
  if (notchRadius <= 0) return body;

  final notches = Path()
    ..addOval(
      Rect.fromCircle(center: Offset(0, size.height / 2), radius: notchRadius),
    )
    ..addOval(
      Rect.fromCircle(
        center: Offset(size.width, size.height / 2),
        radius: notchRadius,
      ),
    );

  return Path.combine(PathOperation.difference, body, notches);
}
