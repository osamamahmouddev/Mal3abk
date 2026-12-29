import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter/services.dart';

import '../../../../core/animations/app_animations.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/press_scale_widget.dart';
import '../../../../core/styles/app_icons.dart';

/// Compact team actions aligned beside the page title.
class MyTeamsHeaderActionsWidget extends StatelessWidget {
  const MyTeamsHeaderActionsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0.88, end: 1),
          duration: AppAnimations.duration(context, AppAnimations.slow),
          curve: AppAnimations.spring,
          builder: (context, focusProgress, child) {
            final glowProgress = (1 - focusProgress).clamp(0.0, 1.0);
            return Transform.scale(
              scale: focusProgress,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20.r),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.goldDark.withValues(
                        alpha: 0.2 * glowProgress,
                      ),
                      blurRadius: 14 * glowProgress,
                      spreadRadius: 2 * glowProgress,
                    ),
                  ],
                ),
                child: child,
              ),
            );
          },
          child: PressScaleWidget(
            child: Tooltip(
              message: 'teams.list.rankings'.tr(context: context),
              child: Material(
                color: AppColors.goldLight,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13.r),
                  side: const BorderSide(color: AppColors.goldBorder),
                ),
                child: InkWell(
                  customBorder: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13.r),
                  ),
                  onTap: () {
                    HapticFeedback.selectionClick();
                    Navigator.of(context).pushNamed(AppRoutes.rankings);
                  },
                  child: SizedBox(
                    width: 38.r,
                    height: 38.r,
                    child: Center(
                      child: Icon(
                        AppIcons.emojiEventsOutlined,
                        size: 20.r,
                        color: AppColors.goldDark,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsetsDirectional.only(start: 8.w, end: 3.w),
          child: PressScaleWidget(
            child: Material(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(10.r),
              child: InkWell(
                borderRadius: BorderRadius.circular(10.r),
                onTap: () {
                  HapticFeedback.selectionClick();
                  Navigator.of(context).pushNamed(AppRoutes.joinTeamByCode);
                },
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 8.h),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Text(
                    'teams.list.join_code'.tr(context: context),
                    maxLines: 1,
                    style: AppTextStyles.font12SemiBold.copyWith(
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        PressScaleWidget(
          child: Material(
            color: colorScheme.secondary,
            borderRadius: BorderRadius.circular(10.r),
            child: InkWell(
              borderRadius: BorderRadius.circular(10.r),
              onTap: () {
                HapticFeedback.lightImpact();
                Navigator.of(context).pushNamed(AppRoutes.createTeam);
              },
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 7.h),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      AppIcons.addRounded,
                      size: 15.r,
                      color: colorScheme.onSecondary,
                    ),
                    Padding(
                      padding: EdgeInsetsDirectional.only(start: 2.w),
                      child: Text(
                        'teams.list.new_team'.tr(context: context),
                        maxLines: 1,
                        style: AppTextStyles.font11Bold.copyWith(
                          color: colorScheme.onSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
