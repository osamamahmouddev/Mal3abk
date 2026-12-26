import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../teams/data/models/team_profile_model.dart';
import 'challenge_lineup_player_avatar_widget.dart';

class ChallengeLineupPitchWidget extends StatelessWidget {
  const ChallengeLineupPitchWidget({required this.profile, super.key});

  final TeamProfileModel profile;

  @override
  Widget build(BuildContext context) {
    final tactics = profile.tactics!;
    final positions = tactics.formation.positions;
    final membersById = {
      for (final member in profile.roster) member.playerId: member,
    };
    final slotCount = math.min(positions.length, tactics.slots.length);

    return ClipRRect(
      borderRadius: BorderRadius.circular(16.r),
      child: AspectRatio(
        aspectRatio: 0.94,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;
            return Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                const Positioned.fill(
                  child: CustomPaint(painter: ChallengePitchMarkingsPainter()),
                ),
                for (var slot = 0; slot < slotCount; slot++)
                  Positioned(
                    left: positions[slot].dx * width - 31.w,
                    top: (1 - positions[slot].dy) * height - 25.h,
                    child: SizedBox(
                      width: 62.w,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 34.r,
                            height: 34.r,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: slot == 0
                                  ? AppColors.accentGold
                                  : AppColors.brandRed,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.white,
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.brandNavy.withValues(
                                    alpha: 0.2,
                                  ),
                                  blurRadius: 5.r,
                                  offset: Offset(0, 2.h),
                                ),
                              ],
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: switch (tactics.slots[slot]) {
                              final playerId?
                                  when membersById[playerId] != null =>
                                ChallengeLineupPlayerAvatarWidget(
                                  name:
                                      membersById[playerId]!.playerName ?? '؟',
                                  avatarUrl: membersById[playerId]!.avatarUrl,
                                  isGoalkeeper: slot == 0,
                                ),
                              _ => Text(
                                '—',
                                style: AppTextStyles.font13Bold.copyWith(
                                  color: AppColors.white,
                                ),
                              ),
                            },
                          ),
                          SizedBox(
                            width: 62.w,
                            child: Text(
                              switch (tactics.slots[slot]) {
                                final playerId? =>
                                  membersById[playerId]?.playerName ?? '—',
                                null => '—',
                              },
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.font11Bold.copyWith(
                                color: AppColors.white,
                                shadows: const [
                                  Shadow(
                                    color: AppColors.brandNavy,
                                    blurRadius: 3,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class ChallengePitchMarkingsPainter extends CustomPainter {
  const ChallengePitchMarkingsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final stripeHeight = size.height / 10;
    for (var stripe = 0; stripe < 10; stripe++) {
      canvas.drawRect(
        Rect.fromLTWH(0, stripe * stripeHeight, size.width, stripeHeight),
        Paint()
          ..color = stripe.isEven
              ? AppColors.pitchGreen
              : AppColors.pitchGreenDark,
      );
    }

    final linePaint = Paint()
      ..color = AppColors.white.withValues(alpha: 0.84)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final inset = size.width * 0.055;
    final field = Rect.fromLTRB(
      inset,
      inset,
      size.width - inset,
      size.height - inset,
    );
    final boxWidth = field.width * 0.54;
    final boxHeight = field.height * 0.12;
    final smallWidth = field.width * 0.28;
    final smallHeight = field.height * 0.045;
    canvas
      ..drawRect(field, linePaint)
      ..drawLine(
        Offset(field.left, size.height / 2),
        Offset(field.right, size.height / 2),
        linePaint,
      )
      ..drawCircle(
        Offset(size.width / 2, size.height / 2),
        size.width * 0.14,
        linePaint,
      )
      ..drawRect(
        Rect.fromLTWH(
          (size.width - boxWidth) / 2,
          field.top,
          boxWidth,
          boxHeight,
        ),
        linePaint,
      )
      ..drawRect(
        Rect.fromLTWH(
          (size.width - boxWidth) / 2,
          field.bottom - boxHeight,
          boxWidth,
          boxHeight,
        ),
        linePaint,
      )
      ..drawRect(
        Rect.fromLTWH(
          (size.width - smallWidth) / 2,
          field.top,
          smallWidth,
          smallHeight,
        ),
        linePaint,
      )
      ..drawRect(
        Rect.fromLTWH(
          (size.width - smallWidth) / 2,
          field.bottom - smallHeight,
          smallWidth,
          smallHeight,
        ),
        linePaint,
      );
  }

  @override
  bool shouldRepaint(covariant ChallengePitchMarkingsPainter oldDelegate) =>
      false;
}
