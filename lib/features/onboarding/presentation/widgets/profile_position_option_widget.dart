import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/animations/app_animations.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../profile/data/models/player_attributes.dart';
import 'profile_position_pitch_illustration_widget.dart';

class ProfilePositionOptionWidget extends StatelessWidget {
  const ProfilePositionOptionWidget({
    required this.position,
    required this.label,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  final PlayerPosition position;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(18.r);
    final textColor = isSelected
        ? (isDark ? colorScheme.onPrimary : AppColors.white)
        : (isDark ? colorScheme.onSurface : AppColors.textPrimary);

    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: AnimatedContainer(
        duration: AppAnimations.duration(context, AppAnimations.base),
        curve: AppAnimations.standard,
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? colorScheme.primary : AppColors.brandSurface)
              : (isDark
                    ? colorScheme.surfaceContainerHighest
                    : AppColors.white),
          borderRadius: radius,
          border: Border.all(
            color: isSelected
                ? (isDark ? colorScheme.secondary : AppColors.brandRed)
                : (isDark ? colorScheme.outline : AppColors.borderCard),
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.navyShadow12,
                    blurRadius: 12.r,
                    offset: Offset(0, 4.h),
                  ),
                ]
              : null,
        ),
        child: Material(
          color: AppColors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Container(
              height: 132.h,
              padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 8.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ProfilePositionPitchIllustrationWidget(
                    position: position,
                    isSelected: isSelected,
                    isDark: isDark,
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.font16Bold.copyWith(color: textColor),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
