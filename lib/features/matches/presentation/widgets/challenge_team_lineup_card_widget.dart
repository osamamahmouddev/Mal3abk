import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/extensions/app_display_extensions.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../../../../core/widgets/soccer_ball_icon_widget.dart';
import '../../../teams/data/models/team_profile_model.dart';
import 'challenge_lineup_pitch_widget.dart';
import 'challenge_team_join_button_widget.dart';

class ChallengeTeamLineupCardWidget extends StatelessWidget {
  const ChallengeTeamLineupCardWidget({
    required this.profile,
    required this.opponentName,
    required this.challengeDateUtc,
    super.key,
  });

  final TeamProfileModel profile;
  final String opponentName;
  final DateTime challengeDateUtc;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final tactics = profile.tactics;
    final playerCount = profile.roster.length;

    return CustomCardWidget(
      borderRadius: 20,
      padding: EdgeInsets.all(14.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 44.r,
                      height: 44.r,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.teamColorFromHex(profile.teamColor),
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        profile.name.initials,
                        style: AppTextStyles.font13Bold.copyWith(
                          color: AppColors.white,
                        ),
                      ),
                    ),
                    hSpace(10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.font16Bold,
                          ),
                          hSpace(3),
                          Text(
                            'matches.matchup_players_count'.tr(
                              context: context,
                              args: [playerCount.toString()],
                            ),
                            style: AppTextStyles.font12Regular.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (profile.isRecruiting)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: AppColors.successLight,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Text(
                    'matches.matchup_recruiting'.tr(context: context),
                    style: AppTextStyles.font11Regular.copyWith(
                      color: AppColors.successText,
                    ),
                  ),
                ),
            ],
          ),
          hSpace(14),
          if (tactics == null)
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Column(
                children: [
                  SoccerBallIconWidget(size: 30.r),
                  hSpace(6),
                  Text(
                    'matches.matchup_lineup_missing'.tr(context: context),
                    style: AppTextStyles.font12Medium.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    'matches.matchup_lineup_saved'.tr(context: context),
                    style: AppTextStyles.font13Bold,
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 5.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.infoLight,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Text(
                    tactics.formationName,
                    style: AppTextStyles.font12Bold.copyWith(
                      color: colorScheme.secondary,
                    ),
                  ),
                ),
              ],
            ),
            hSpace(8),
            ChallengeLineupPitchWidget(profile: profile),
          ],
          if (profile.roster.isNotEmpty) ...[
            hSpace(12),
            Wrap(
              spacing: 6.w,
              runSpacing: 6.h,
              children: [
                for (final member in profile.roster)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 9.w,
                      vertical: 6.h,
                    ),
                    decoration: BoxDecoration(
                      color: member.isCaptain
                          ? AppColors.goldLight
                          : colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(18.r),
                    ),
                    child: Text(
                      member.playerName ?? '—',
                      style: AppTextStyles.font11Regular.copyWith(
                        color: member.isCaptain
                            ? AppColors.goldDark
                            : colorScheme.onSurface,
                      ),
                    ),
                  ),
              ],
            ),
          ],
          if (profile.isRecruiting && !profile.isCallerMember) ...[
            hSpace(14),
            ChallengeTeamJoinButtonWidget(
              teamId: profile.id,
              opponentName: opponentName,
              challengeDateUtc: challengeDateUtc,
            ),
            hSpace(7),
            Text(
              'matches.matchup_join_note'.tr(context: context),
              style: AppTextStyles.font11Regular.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}
