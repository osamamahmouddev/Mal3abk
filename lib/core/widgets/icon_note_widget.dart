import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../app/app_spaces.dart';
import '../styles/app_colors.dart';
import '../styles/app_text_styles.dart';

/// Light gray note box with a leading 18px icon.
class IconNoteWidget extends StatelessWidget {
  const IconNoteWidget({
    required this.icon,
    required this.text,
    super.key,
    this.iconColor,
  });

  final IconData icon;
  final String text;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(14.w, 12.h, 14.w, 12.h),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 1.h),
            child: Icon(
              icon,
              size: 18.r,
              color: iconColor ?? AppColors.navyText,
            ),
          ),
          vSpace(9),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.font13Regular.copyWith(
                color: colorScheme.onSurfaceVariant,
                height: 20 / 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
