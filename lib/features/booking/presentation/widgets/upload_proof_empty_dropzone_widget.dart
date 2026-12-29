import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_icons.dart';
import '../../../../core/styles/app_text_styles.dart';

/// The receipt box before a photo is chosen.
class UploadProofEmptyDropzoneWidget extends StatelessWidget {
  const UploadProofEmptyDropzoneWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 196.h,
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56.r,
            height: 56.r,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              shape: BoxShape.circle,
            ),
            child: Icon(
              AppIcons.upload,
              size: 26.r,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          hSpace(8),
          Text(
            'booking.upload.title'.tr(context: context),
            style: AppTextStyles.font16Bold,
          ),
          hSpace(10),
          Text(
            'booking.upload.formats'.tr(context: context),
            style: AppTextStyles.font13Regular,
          ),
          hSpace(10),
          Text(
            'booking.upload.pick'.tr(context: context),
            style: AppTextStyles.font13SemiBold.copyWith(
              color: Theme.of(context).colorScheme.primary,
              decoration: TextDecoration.underline,
              decorationColor: Theme.of(context).colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}
