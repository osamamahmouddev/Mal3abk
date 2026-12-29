import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../profile/data/models/player_attributes.dart';
import 'profile_position_pitch_painter.dart';

class ProfilePositionPitchIllustrationWidget extends StatelessWidget {
  const ProfilePositionPitchIllustrationWidget({
    required this.position,
    required this.isSelected,
    required this.isDark,
    super.key,
  });

  final PlayerPosition position;
  final bool isSelected;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52.w,
      height: 64.h,
      alignment: Alignment.center,
      child: CustomPaint(
        size: Size(52.w, 64.h),
        painter: ProfilePositionPitchPainter(
          position: position,
          isSelected: isSelected,
          isDark: isDark,
        ),
      ),
    );
  }
}
