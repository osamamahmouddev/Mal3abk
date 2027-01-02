import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/utils/cairo_time.dart';
import '../../data/models/internal_game_model.dart';
import 'internal_game_card_ball_widget.dart';

class InternalGameListCardHeaderWidget extends StatelessWidget {
  const InternalGameListCardHeaderWidget({required this.game, super.key});

  final InternalGameModel game;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final headerForeground = isDark
        ? colorScheme.onPrimaryContainer
        : AppColors.white;
    final time = CairoTime.fromUtc(game.startsAtUtc);
    final timeLabel = TimeOfDay.fromDateTime(time).format(context);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 9.h),
      decoration: BoxDecoration(
        color: isDark ? colorScheme.primaryContainer : AppColors.brandSurface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22.r)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'internal_games.kickoff'.tr(context: context),
                  style: AppTextStyles.font11Regular.copyWith(
                    color: headerForeground.withValues(alpha: 0.75),
                  ),
                ),
                Text(
                  timeLabel,
                  style: AppTextStyles.font24Bold.copyWith(
                    color: headerForeground,
                  ),
                ),
              ],
            ),
          ),
          const InternalGameCardBallWidget(),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: game.status == 4
                      ? colorScheme.error
                      : headerForeground.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999.r),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 6.h,
                  ),
                  child: Text(
                    'internal_games.status_${game.status}'.tr(context: context),
                    style: AppTextStyles.font12SemiBold.copyWith(
                      color: headerForeground,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
