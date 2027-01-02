import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../app/app_spaces.dart';
import '../styles/app_text_styles.dart';

class CustomChipWidget extends StatelessWidget {
  const CustomChipWidget({
    required this.label,
    required this.isSelected,
    required this.onTap,
    super.key,
    this.icon,
    this.count,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Widget? icon;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final effectiveRadius = BorderRadius.circular(10.r);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: effectiveRadius,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: isSelected
                ? colorScheme.primaryContainer
                : colorScheme.surface,
            borderRadius: effectiveRadius,
            border: Border.all(
              color: isSelected ? colorScheme.primary : colorScheme.outline,
              width: 1.2,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[icon!, vSpace(6)],
              Text(
                label,
                style: isSelected
                    ? AppTextStyles.font13SemiBold.copyWith(
                        color: colorScheme.onPrimaryContainer,
                      )
                    : AppTextStyles.font13Regular.copyWith(
                        color: colorScheme.onSurface,
                      ),
              ),
              if (count != null) ...[
                vSpace(6),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? colorScheme.onPrimaryContainer.withValues(alpha: 0.2)
                        : colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    count.toString(),
                    style: AppTextStyles.font11Bold.copyWith(
                      color: isSelected
                          ? colorScheme.onPrimaryContainer
                          : colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
