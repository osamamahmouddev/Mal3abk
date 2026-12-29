import 'package:flutter/material.dart';

import '../../../../core/styles/app_colors.dart';
import '../../../profile/data/models/player_attributes.dart';

class ProfilePositionPitchPainter extends CustomPainter {
  const ProfilePositionPitchPainter({
    required this.position,
    required this.isSelected,
    required this.isDark,
  });

  final PlayerPosition position;
  final bool isSelected;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final lineColor = isSelected
        ? (isDark ? AppColors.black.withValues(alpha: 0.55) : AppColors.white60)
        : (isDark ? AppColors.darkTextSecondary : AppColors.textMuted);
    final linePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final field = Rect.fromLTWH(
      size.width * 0.18,
      size.height * 0.04,
      size.width * 0.64,
      size.height * 0.92,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(field, Radius.circular(size.width * 0.08)),
      linePaint,
    );

    final zone = switch (position) {
      PlayerPosition.goalkeeper => Rect.fromLTWH(
        field.left + field.width * 0.14,
        field.top + field.height * 0.78,
        field.width * 0.72,
        field.height * 0.12,
      ),
      PlayerPosition.defender => Rect.fromLTWH(
        field.left + field.width * 0.14,
        field.top + field.height * 0.62,
        field.width * 0.72,
        field.height * 0.12,
      ),
      PlayerPosition.midfielder => Rect.fromLTWH(
        field.left + field.width * 0.14,
        field.top + field.height * 0.43,
        field.width * 0.72,
        field.height * 0.12,
      ),
      PlayerPosition.forward => Rect.fromLTWH(
        field.left + field.width * 0.14,
        field.top + field.height * 0.25,
        field.width * 0.72,
        field.height * 0.12,
      ),
    };

    if (isSelected) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(zone, Radius.circular(size.width * 0.06)),
        Paint()..color = AppColors.brandRed.withValues(alpha: 0.4),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(zone, Radius.circular(size.width * 0.06)),
        Paint()
          ..color = AppColors.brandRed
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }

    final centerY = field.top + field.height / 2;
    canvas.drawLine(
      Offset(field.left, centerY),
      Offset(field.right, centerY),
      linePaint,
    );
    canvas.drawCircle(
      Offset(field.center.dx, centerY),
      size.width * 0.1,
      linePaint,
    );

    final goalWidth = field.width * 0.4;
    final goalHeight = field.height * 0.12;
    final topGoal = Rect.fromLTWH(
      field.center.dx - goalWidth / 2,
      field.top,
      goalWidth,
      goalHeight,
    );
    final bottomGoal = Rect.fromLTWH(
      field.center.dx - goalWidth / 2,
      field.bottom - goalHeight,
      goalWidth,
      goalHeight,
    );
    canvas.drawRect(topGoal, linePaint);
    canvas.drawRect(bottomGoal, linePaint);
  }

  @override
  bool shouldRepaint(ProfilePositionPitchPainter oldDelegate) =>
      oldDelegate.position != position || oldDelegate.isSelected != isSelected;
}
