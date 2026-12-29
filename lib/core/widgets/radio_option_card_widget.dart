import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../app/app_spaces.dart';
import '../styles/app_motion.dart';
import '../styles/app_text_styles.dart';

/// White option card with a leading radio, title and subtitle.
class RadioOptionCardWidget extends StatelessWidget {
  const RadioOptionCardWidget({
    required this.title,
    required this.isSelected,
    required this.onTap,
    super.key,
    this.subtitle,
    this.titleStyle,
  });

  final String title;
  final String? subtitle;
  final bool isSelected;
  final VoidCallback onTap;
  final TextStyle? titleStyle;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(14.r);

    return AnimatedContainer(
      duration: AppMotion.medium,
      curve: AppMotion.standard,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: radius,
        border: Border.all(
          color: isSelected ? colorScheme.primary : colorScheme.outline,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: AppMotion.medium,
                  width: 20.r,
                  height: 20.r,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? colorScheme.primary
                          : colorScheme.outline,
                      width: 2,
                    ),
                  ),
                  child: AnimatedScale(
                    scale: isSelected ? 1 : 0,
                    duration: AppMotion.medium,
                    curve: AppMotion.emphasized,
                    child: Container(
                      width: 10.r,
                      height: 10.r,
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
                vSpace(12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: titleStyle ?? AppTextStyles.font15Bold,
                      ),
                      if (subtitle != null) ...[
                        hSpace(2),
                        Text(subtitle!, style: AppTextStyles.font12Regular),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
