import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';

class TeamStatBoxWidget extends StatelessWidget {
  const TeamStatBoxWidget({
    required this.value,
    required this.label,
    super.key,
    this.valueColor = AppColors.textPrimary,
  });

  final String value;
  final String label;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isZero = value == '٠' || value == '0';
    return Container(
      height: context.textHeight(69.h),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: AppTextStyles.font20Bold.copyWith(
              color: valueColor == AppColors.textPrimary
                  ? colorScheme.onSurface
                  : valueColor,
              fontSize: isZero ? 24.sp : 20.sp,
            ),
          ),
          hSpace(2),
          Text(label, style: AppTextStyles.font11Regular),
        ],
      ),
    );
  }
}
