import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/animations/app_animations.dart';
import '../../../../core/styles/app_text_styles.dart';

class PitchDayTileWidget extends StatelessWidget {
  const PitchDayTileWidget({
    required this.dayName,
    required this.dayNumber,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  final String dayName;
  final String dayNumber;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(12.r);
    final fg = isSelected ? colorScheme.onPrimary : colorScheme.onSurface;

    final duration = AppAnimations.duration(context, AppAnimations.base);
    return AnimatedScale(
      duration: duration,
      curve: AppAnimations.spring,
      scale: isSelected ? 1.06 : 1,
      child: AnimatedContainer(
        duration: duration,
        curve: AppAnimations.standard,
        decoration: BoxDecoration(
          color: isSelected ? colorScheme.primary : colorScheme.surface,
          borderRadius: radius,
          border: Border.all(
            color: isSelected ? colorScheme.primary : colorScheme.outline,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Container(
              height: 58.h,
              alignment: Alignment.center,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    dayName,
                    style: AppTextStyles.font10Regular.copyWith(color: fg),
                    maxLines: 1,
                  ),
                  Text(
                    dayNumber,
                    style: AppTextStyles.font17Bold.copyWith(color: fg),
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
