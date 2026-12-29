import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/animations/app_animations.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';

class AccountRoleSwitchTabWidget extends StatelessWidget {
  const AccountRoleSwitchTabWidget({
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final foreground = selected
        // The animated selection pill is navy in light mode and the orange
        // accent in dark mode. Keep the label explicitly contrasted with the
        // pill instead of relying on onPrimaryContainer, whose generated
        // value can be nearly identical to the pill color.
        ? (isDark ? AppColors.brandNavy : AppColors.white)
        : colorScheme.onSurfaceVariant;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (selected) return;
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Container(
          constraints: BoxConstraints(minHeight: 48.h),
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: AnimatedDefaultTextStyle(
                  duration: AppAnimations.duration(context, AppAnimations.fast),
                  curve: AppAnimations.standard,
                  style:
                      (selected
                              ? AppTextStyles.font14SemiBold
                              : AppTextStyles.font14Medium)
                          .copyWith(color: foreground),
                  child: Text(label, overflow: TextOverflow.ellipsis),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
