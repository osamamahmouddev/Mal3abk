import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/extensions/app_display_extensions.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';

class SquadPromoProgressColumnWidget extends StatelessWidget {
  const SquadPromoProgressColumnWidget({
    required this.label,
    required this.current,
    required this.total,
    super.key,
  });

  final String label;
  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    final lang = context.locale.languageCode;
    // A bigger team still needs only the required number.
    final counted = math.min(current, total);
    final progress = total == 0 ? 0.0 : (current / total).clamp(0.0, 1.0);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.w),
      child: Column(
        children: [
          Text(
            '${counted.toLocalizedDigits(lang)}/${total.toLocalizedDigits(lang)}',
            style: AppTextStyles.font20Bold.copyWith(color: AppColors.redText),
          ),
          hSpace(4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: AppTextStyles.font12Regular,
          ),
          hSpace(8),
          LinearProgressIndicator(
            value: progress,
            color: AppColors.brandRed,
            backgroundColor: AppColors.border,
          ),
        ],
      ),
    );
  }
}
