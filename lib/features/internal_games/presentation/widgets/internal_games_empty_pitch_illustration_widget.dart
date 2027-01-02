import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/styles/app_colors.dart';

class InternalGamesEmptyPitchIllustrationWidget extends StatelessWidget {
  const InternalGamesEmptyPitchIllustrationWidget({
    required this.isDark,
    super.key,
  });

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final lineColor = isDark ? AppColors.darkPitchLine : AppColors.textMuted;
    final pitchColor = isDark
        ? AppColors.darkInputBackground
        : AppColors.lightSurface;
    final pitchLine = lineColor.withValues(alpha: 0.55);

    return Container(
      width: 184.w,
      height: 108.h,
      decoration: BoxDecoration(
        color: pitchColor,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: EdgeInsets.all(8.r),
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: pitchLine),
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
          ),
          Container(width: 1.2.w, height: 88.h, color: pitchLine),
          Container(
            width: 42.r,
            height: 42.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.successGreen.withValues(alpha: 0.65),
                width: 1.5,
              ),
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Container(
              width: 18.w,
              height: 38.h,
              decoration: BoxDecoration(
                border: Border.all(color: pitchLine),
                borderRadius: BorderRadiusDirectional.horizontal(
                  start: Radius.circular(3.r),
                ),
              ),
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Container(
              width: 18.w,
              height: 38.h,
              decoration: BoxDecoration(
                border: Border.all(color: pitchLine),
                borderRadius: BorderRadiusDirectional.horizontal(
                  end: Radius.circular(3.r),
                ),
              ),
            ),
          ),
          Container(
            width: 10.r,
            height: 10.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.successGreen,
              boxShadow: [
                BoxShadow(
                  color: AppColors.successGreen.withValues(alpha: 0.28),
                  blurRadius: 10.r,
                  spreadRadius: 2.r,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
