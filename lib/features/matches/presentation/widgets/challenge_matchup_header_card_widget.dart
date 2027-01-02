import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/utils/cairo_time.dart';
import '../../../../core/widgets/app_badge_widget.dart';
import '../../data/models/global_challenge_model.dart';
import '../../data/models/team_challenge_model.dart';
import '../../../teams/data/models/team_profile_model.dart';
import 'challenge_team_profile_identity_widget.dart';

class ChallengeMatchupHeaderCardWidget extends StatelessWidget {
  const ChallengeMatchupHeaderCardWidget({
    required this.challenge,
    required this.challenger,
    required this.challenged,
    super.key,
  });

  final GlobalChallengeModel challenge;
  final TeamProfileModel challenger;
  final TeamProfileModel challenged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [AppColors.brandSurfaceRaised, AppColors.brandSurface],
        ),
        borderRadius: BorderRadius.circular(22.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandSurface.withValues(alpha: 0.16),
            blurRadius: 18.r,
            offset: Offset(0, 8.h),
          ),
        ],
      ),
      child: Column(
        children: [
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: AppBadgeWidget(
              text: 'matches.challenge.status.${challenge.status.name}'.tr(
                context: context,
              ),
              type: challenge.status == ChallengeStatus.accepted
                  ? AppBadgeType.success
                  : challenge.status == ChallengeStatus.pending ||
                        challenge.status == ChallengeStatus.counterProposed
                  ? AppBadgeType.warning
                  : AppBadgeType.neutral,
            ),
          ),
          hSpace(12),
          Row(
            children: [
              Expanded(
                child: ChallengeTeamProfileIdentityWidget(profile: challenger),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 8.w),
                child: Text(
                  'common.vs'.tr(context: context),
                  style: AppTextStyles.font15Bold.copyWith(
                    color: AppColors.accentGold,
                  ),
                ),
              ),
              Expanded(
                child: ChallengeTeamProfileIdentityWidget(profile: challenged),
              ),
            ],
          ),
          hSpace(14),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: AppColors.white10,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: AppColors.white10),
            ),
            child: Column(
              children: [
                Text(
                  CairoTime.dayAndTime(
                    challenge.proposedDateUtc,
                    context.locale.languageCode,
                  ),
                  style: AppTextStyles.font14Bold.copyWith(
                    color: AppColors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                hSpace(4),
                Text(
                  [
                    'matches.minutes'.tr(
                      context: context,
                      args: [challenge.proposedDurationMinutes.toString()],
                    ),
                    ?challenge.proposedVenueName,
                  ].join(' · '),
                  style: AppTextStyles.font12Regular.copyWith(
                    color: AppColors.onNavyMuted,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
