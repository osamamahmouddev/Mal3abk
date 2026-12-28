import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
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
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(10.r),
    decoration: BoxDecoration(
      color: Theme.of(context).scaffoldBackgroundColor,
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
                  color: AppColors.brandNavy,
                ),
              ),
            ),
            Text(
              NumberFormat.decimalPattern(
                context.locale.languageCode,
              ).format(players.length),
              style: AppTextStyles.font13Bold.copyWith(
                color: AppColors.brandRed,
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
                  padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 5.h),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(999.r),
                    border: Border.all(color: AppColors.borderCard),
                  ),
                  child: Text(
                    player.playerName,
                    style: AppTextStyles.font11Regular.copyWith(
                      color: AppColors.textPrimary,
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
