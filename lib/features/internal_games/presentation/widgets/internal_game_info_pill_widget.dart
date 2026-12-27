import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';

class InternalGameInfoPillWidget extends StatelessWidget {
  const InternalGameInfoPillWidget({
    required this.text,
    required this.icon,
    super.key,
  });

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    constraints: BoxConstraints(maxWidth: 250.w),
    padding: EdgeInsetsDirectional.fromSTEB(9.w, 6.h, 10.w, 6.h),
    decoration: BoxDecoration(
      color: AppColors.white10,
      borderRadius: BorderRadius.circular(999.r),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15.r, color: AppColors.white),
        vSpace(5),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.font12SemiBold.copyWith(
              color: AppColors.white,
            ),
          ),
        ),
      ],
    ),
  );
}
