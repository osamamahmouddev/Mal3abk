import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../teams/data/models/team_member_model.dart';
import 'challenge_lineup_player_avatar_widget.dart';

class ChallengeLineupPlayerPositionWidget extends StatelessWidget {
  const ChallengeLineupPlayerPositionWidget({
    required this.progress,
    required this.member,
    required this.isGoalkeeper,
    super.key,
  });

  final double progress;
  final TeamMemberModel? member;
  final bool isGoalkeeper;

  @override
  Widget build(BuildContext context) {
    final visibleProgress = progress.clamp(0.0, 1.0);
    return Opacity(
      opacity: visibleProgress,
      child: Transform.translate(
        offset: Offset(0, 12.h * (1 - progress)),
        child: Transform.scale(
          scale: 0.72 + (progress * 0.28),
          child: Container(
            width: 62.w,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 34.r,
                  height: 34.r,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isGoalkeeper
                        ? AppColors.accentGold
                        : AppColors.brandRed,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.white, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.brandNavy.withValues(alpha: 0.2),
                        blurRadius: 5.r,
                        offset: Offset(0, 2.h),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: member == null
                      ? Text(
                          '—',
                          style: AppTextStyles.font13Bold.copyWith(
                            color: AppColors.white,
                          ),
                        )
                      : ChallengeLineupPlayerAvatarWidget(
                          name: member!.playerName ?? '؟',
                          avatarUrl: member!.avatarUrl,
                          isGoalkeeper: isGoalkeeper,
                        ),
                ),
                Text(
                  member?.playerName ?? '—',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.font11Bold.copyWith(
                    color: AppColors.white,
                    shadows: const [
                      Shadow(color: AppColors.brandNavy, blurRadius: 3),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
