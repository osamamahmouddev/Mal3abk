import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/utils/cairo_time.dart';
import '../../../../core/widgets/app_badge_widget.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../../data/models/global_challenge_model.dart';
import '../../data/models/team_challenge_model.dart';
import 'challenge_team_identity_widget.dart';
import 'challenge_matchup_bottom_sheet_widget.dart';

class GlobalChallengeMatchupCardWidget extends StatelessWidget {
  const GlobalChallengeMatchupCardWidget({required this.challenge, super.key});

  final GlobalChallengeModel challenge;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textDirection = Directionality.of(context);
    final challenger = challenge.challengerTeamName;
    final challenged = challenge.challengedTeamName;

    return CustomCardWidget(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.zero,
      borderRadius: 20,
      child: InkWell(
        borderRadius: BorderRadius.circular(20.r),
        onTap: () => ChallengeMatchupBottomSheetWidget.show(
          context,
          challenge: challenge,
        ),
        child: Padding(
          padding: EdgeInsets.all(14.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: AppBadgeWidget(
                  text: 'matches.challenge.status.${challenge.status.name}'.tr(
                    context: context,
                  ),
                  type: _badgeType(challenge.status),
                ),
              ),
              hSpace(8),
              Row(
                children: [
                  Expanded(
                    child: ChallengeTeamIdentityWidget(
                      name: challenger,
                      color: AppColors.brandNavy,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10.w),
                    child: Text(
                      'common.vs'.tr(context: context),
                      style: AppTextStyles.font13Bold.copyWith(
                        color: AppColors.accentGold,
                      ),
                    ),
                  ),
                  Expanded(
                    child: ChallengeTeamIdentityWidget(
                      name: challenged,
                      color: AppColors.brandRed,
                    ),
                  ),
                ],
              ),
              hSpace(12),
              Container(
                padding: EdgeInsetsDirectional.fromSTEB(10.w, 9.h, 10.w, 9.h),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_month_rounded,
                      size: 16.r,
                      color: AppColors.textSecondary,
                    ),
                    hSpace(6),
                    Expanded(
                      child: Text(
                        CairoTime.dayAndTime(
                          challenge.proposedDateUtc,
                          context.locale.languageCode,
                        ),
                        style: AppTextStyles.font12Medium,
                        textDirection: textDirection,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      'matches.minutes'.tr(
                        context: context,
                        args: [challenge.proposedDurationMinutes.toString()],
                      ),
                      style: AppTextStyles.font11Regular.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (challenge.proposedVenueName case final venueName?) ...[
                hSpace(7),
                Row(
                  children: [
                    Icon(
                      Icons.stadium_outlined,
                      size: 16.r,
                      color: AppColors.textSecondary,
                    ),
                    hSpace(6),
                    Expanded(
                      child: Text(
                        venueName,
                        style: AppTextStyles.font12Regular.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
              hSpace(10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'matches.matchup_view_details'.tr(context: context),
                    style: AppTextStyles.font12SemiBold.copyWith(
                      color: colorScheme.secondary,
                    ),
                  ),
                  hSpace(4),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 16.r,
                    color: colorScheme.secondary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  AppBadgeType _badgeType(ChallengeStatus status) => switch (status) {
    ChallengeStatus.pending ||
    ChallengeStatus.counterProposed => AppBadgeType.warning,
    ChallengeStatus.accepted => AppBadgeType.success,
    ChallengeStatus.declined ||
    ChallengeStatus.cancelled ||
    ChallengeStatus.expired => AppBadgeType.neutral,
  };
}
