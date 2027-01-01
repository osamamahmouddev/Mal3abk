import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_icons.dart';
import '../../../../core/styles/app_text_styles.dart';
import 'squad_promo_coupon_perforation_widget.dart';
import 'squad_promo_coupon_surface_widget.dart';

/// A ticket-shaped summary that makes the team reward recognizable at a glance.
class SquadPromoCouponBannerWidget extends StatelessWidget {
  const SquadPromoCouponBannerWidget({
    required this.title,
    required this.details,
    required this.discountPercent,
    super.key,
    this.onTap,
    this.compact = false,
    this.showNotches = true,
  });

  final String title;
  final String details;
  final int discountPercent;
  final VoidCallback? onTap;
  final bool compact;
  final bool showNotches;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final couponColors = isDark
        ? [AppColors.brandPrimaryDark, AppColors.darkAccentStrong]
        : [AppColors.brandRed, AppColors.brandNavy];
    final couponBorder = isDark
        ? AppColors.darkAccent.withValues(alpha: .48)
        : AppColors.white.withValues(alpha: .28);
    final couponShadow = isDark
        ? AppColors.darkAccentStrong.withValues(alpha: .32)
        : AppColors.brandNavy.withValues(alpha: .18);
    final discountLabel = NumberFormat.percentPattern(
      context.locale.toString(),
    ).format(discountPercent / 100);
    final height = compact ? 64.h : 104.h;
    final isRtl = context.locale.languageCode == 'ar';

    final discount = Container(
      width: compact ? 62.w : 76.w,
      height: compact ? 42.h : 62.h,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.accentGold,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Text(
        discountLabel,
        maxLines: 1,
        style: (compact ? AppTextStyles.font16Bold : AppTextStyles.font20Bold)
            .copyWith(color: AppColors.brandNavy),
      ),
    );

    final copy = Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                AppIcons.percentRounded,
                size: compact ? 14.sp : 17.sp,
                color: AppColors.white.withValues(alpha: .88),
              ),
              vSpace(5),
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style:
                      (compact
                              ? AppTextStyles.font13Bold
                              : AppTextStyles.font16Bold)
                          .copyWith(color: AppColors.white),
                ),
              ),
            ],
          ),
          if (!compact) hSpace(5),
          Text(
            details,
            maxLines: compact ? 1 : 2,
            overflow: TextOverflow.ellipsis,
            style:
                (compact
                        ? AppTextStyles.font11Regular
                        : AppTextStyles.font13Regular)
                    .copyWith(color: AppColors.white.withValues(alpha: .9)),
          ),
        ],
      ),
    );

    final perforation = SquadPromoCouponPerforationWidget(
      height: compact ? 38.h : 66.h,
      horizontalMargin: compact ? 10.w : 14.w,
    );

    final content = Row(
      children: isRtl
          ? [discount, perforation, copy]
          : [copy, perforation, discount],
    );

    final ticketContent = Container(
      height: height,
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: compact ? 12.w : 18.w,
      ),
      child: content,
    );
    final ticket = SquadPromoCouponSurfaceWidget(
      colors: couponColors,
      borderColor: couponBorder,
      shadowColor: couponShadow,
      shadowElevation: compact ? 3.r : 7.r,
      borderRadius: compact ? 21.r : 25.r,
      notchRadius: showNotches ? 11.r : 0,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(compact ? 21.r : 25.r),
          child: ticketContent,
        ),
      ),
    );

    return Semantics(
      button: onTap != null,
      label: '$title, $discountLabel, $details',
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [ticket],
      ),
    );
  }
}
