import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';

/// Cancelling before the deposit: there is no money to give back.
class CancelUnpaidBoxWidget extends StatelessWidget {
  const CancelUnpaidBoxWidget({super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(16.r),
    decoration: BoxDecoration(
      color: AppColors.successLight,
      borderRadius: BorderRadius.circular(16.r),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'booking.cancel.unpaid_title'.tr(context: context),
          style: AppTextStyles.font15Bold.copyWith(
            color: AppColors.successText,
          ),
        ),
        hSpace(8),
        Text(
          'booking.cancel.unpaid_note'.tr(context: context),
          style: AppTextStyles.font14Regular.copyWith(
            color: AppColors.successText,
          ),
        ),
      ],
    ),
  );
}
