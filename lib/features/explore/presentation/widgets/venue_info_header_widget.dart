import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_icons.dart';
import '../../../../core/styles/app_text_styles.dart';

class VenueInfoHeaderWidget extends StatelessWidget {
  const VenueInfoHeaderWidget({
    required this.name,
    required this.address,
    super.key,
    this.rating,
  });

  final String name;
  final String address;

  /// "٤٫٧ (١٢٤٠)"; null hides the row for a venue nobody rated yet.
  final String? rating;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.surface,
      padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(name, style: AppTextStyles.font21Bold)),
              if (rating case final rating?) ...[
                vSpace(10),
                Icon(Icons.star_rounded, size: 18.r, color: AppColors.goldDark),
                vSpace(3),
                Text(
                  rating,
                  style: AppTextStyles.font14Bold.copyWith(
                    color: AppColors.goldDark,
                  ),
                ),
              ],
            ],
          ),
          hSpace(12),
          Row(
            children: [
              Icon(
                AppIcons.locationOnOutlined,
                size: 14.r,
                color: AppColors.textMuted,
              ),
              vSpace(4),
              Expanded(
                child: Text(
                  address,
                  style: AppTextStyles.font13Regular,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
