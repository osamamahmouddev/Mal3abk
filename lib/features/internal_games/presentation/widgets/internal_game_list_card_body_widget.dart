import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/utils/cairo_time.dart';
import '../../data/models/internal_game_model.dart';
import 'internal_game_attendance_preview_widget.dart';
import 'internal_game_count_pill_widget.dart';
import 'internal_game_metadata_item_widget.dart';

class InternalGameListCardBodyWidget extends StatelessWidget {
  const InternalGameListCardBodyWidget({required this.game, super.key});

  final InternalGameModel game;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final locale = context.locale.languageCode;
    final goingPlayers = game.participants
        .where((player) => player.attendance == 1)
        .toList(growable: false);

    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(14.w, 11.h, 14.w, 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            game.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.font15Bold.copyWith(
              color: colorScheme.onSurface,
            ),
          ),
          hSpace(5),
          Wrap(
            spacing: 9.w,
            runSpacing: 3.h,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              InternalGameMetadataItemWidget(
                icon: Icons.calendar_month_rounded,
                label: CairoTime.dayAndTime(game.startsAtUtc, locale),
              ),
              if (game.location case final location?
                  when location.trim().isNotEmpty)
                InternalGameMetadataItemWidget(
                  icon: Icons.location_on_outlined,
                  label: location,
                ),
            ],
          ),
          hSpace(8),
          Wrap(
            spacing: 6.w,
            runSpacing: 5.h,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              InternalGameAttendancePreviewWidget(players: goingPlayers),
              InternalGameCountPillWidget(
                icon: Icons.check_circle_outline_rounded,
                label: 'internal_games.attendance_count'.tr(
                  context: context,
                  args: [
                    'internal_games.attendance_1'.tr(context: context),
                    NumberFormat.decimalPattern(
                      locale,
                    ).format(goingPlayers.length),
                  ],
                ),
                color: AppColors.successText,
                background: AppColors.successLight,
              ),
              InternalGameCountPillWidget(
                icon: Icons.groups_2_outlined,
                label: 'internal_games.players_per_side_short'.tr(
                  context: context,
                  args: [
                    NumberFormat.decimalPattern(
                      locale,
                    ).format(game.playersPerSide),
                  ],
                ),
                color: colorScheme.onSurfaceVariant,
                background: colorScheme.surfaceContainerHighest,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
