import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../data/models/internal_game_participant_model.dart';

class InternalGameAttendanceStatusWidget extends StatelessWidget {
  const InternalGameAttendanceStatusWidget({
    required this.status,
    required this.players,
    super.key,
  });

  final int status;
  final List<InternalGameParticipantModel> players;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: EdgeInsets.all(10.r),
      decoration: BoxDecoration(
        color: isDark
            ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.62)
            : Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'internal_games.attendance_$status'.tr(context: context),
                  style: AppTextStyles.font13SemiBold.copyWith(
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
              Text(
                NumberFormat.decimalPattern(
                  context.locale.languageCode,
                ).format(players.length),
                style: AppTextStyles.font13Bold.copyWith(
                  color: colorScheme.secondary,
                ),
              ),
            ],
          ),
          if (players.isNotEmpty) ...[
            hSpace(7),
            Wrap(
              spacing: 6.w,
              runSpacing: 6.h,
              children: [
                for (final player in players)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 9.w,
                      vertical: 5.h,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      borderRadius: BorderRadius.circular(999.r),
                      border: Border.all(color: colorScheme.outlineVariant),
                    ),
                    child: Text(
                      player.playerName,
                      style: AppTextStyles.font11Regular.copyWith(
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
