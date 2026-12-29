import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/utils/cairo_time.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../../../../core/widgets/soccer_ball_icon_widget.dart';
import '../../../internal_games/data/models/internal_game_model.dart';
import '../../../internal_games/presentation/widgets/internal_game_attendance_preview_widget.dart';

class HomeInternalGameActivityCardWidget extends StatelessWidget {
  const HomeInternalGameActivityCardWidget({
    required this.game,
    required this.playersNeeded,
    required this.onTap,
    super.key,
  });

  final InternalGameModel game;
  final int playersNeeded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final locale = context.locale.languageCode;
    final me = game.participants.where((player) => player.isMe).firstOrNull;
    final attendanceLabel = me?.attendance == null
        ? 'home.activity.confirm_attendance'.tr(context: context)
        : 'home.activity.change_attendance'.tr(context: context);

    return CustomCardWidget(
      borderRadius: 18,
      padding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 11.h),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 42.r,
                height: 42.r,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: SoccerBallIconWidget(size: 27.r),
              ),
              vSpace(10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'home.activity.internal_game'.tr(
                        context: context,
                        args: [game.title],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.clip,
                      style: AppTextStyles.font14Bold.copyWith(
                        color: colorScheme.onSurface,
                      ),
                    ),
                    hSpace(3),
                    Text(
                      CairoTime.dayAndTime(game.startsAtUtc, locale),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.font12Regular.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              vSpace(8),
              Icon(
                locale == 'ar'
                    ? Icons.chevron_left_rounded
                    : Icons.chevron_right_rounded,
                size: 22.r,
                color: AppColors.textSecondary,
              ),
            ],
          ),
          hSpace(10),
          InternalGameAttendancePreviewWidget(
            players: game.participants
                .where((player) => player.attendance == 1)
                .toList(growable: false),
          ),
          hSpace(10),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 7.h,
                  ),
                  decoration: BoxDecoration(
                    color: playersNeeded == 0
                        ? AppColors.successLight
                        : AppColors.goldLight,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    playersNeeded == 0
                        ? 'home.activity.internal_game_full'.tr(
                            context: context,
                          )
                        : 'home.activity.internal_game_players_needed'.tr(
                            context: context,
                            args: [
                              NumberFormat.decimalPattern(
                                locale,
                              ).format(playersNeeded),
                            ],
                          ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.font12SemiBold.copyWith(
                      color: playersNeeded == 0
                          ? AppColors.successText
                          : AppColors.goldText,
                    ),
                  ),
                ),
              ),
              vSpace(10),
              Text(
                game.canRespond
                    ? attendanceLabel
                    : 'home.activity.view_internal_game'.tr(context: context),
                style: AppTextStyles.font12Bold.copyWith(
                  color: colorScheme.secondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
