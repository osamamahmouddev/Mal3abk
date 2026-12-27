import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_text_styles.dart';

class InternalGameCountPillWidget extends StatelessWidget {
  const InternalGameCountPillWidget({
    required this.icon,
    required this.label,
    required this.color,
    required this.background,
    super.key,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsetsDirectional.fromSTEB(8.w, 5.h, 9.w, 5.h),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(999.r),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14.r, color: color),
        vSpace(4),
        Text(label, style: AppTextStyles.font12SemiBold.copyWith(color: color)),
      ],
    ),
  );
}
