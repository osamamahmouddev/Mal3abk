import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/animations/app_animations.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../teams/data/models/team_member_model.dart';
import '../../../teams/data/models/team_profile_model.dart';
import 'challenge_lineup_player_position_widget.dart';

class ChallengeLineupPitchWidget extends StatefulWidget {
  const ChallengeLineupPitchWidget({required this.profile, super.key});

  final TeamProfileModel profile;

  @override
  State<ChallengeLineupPitchWidget> createState() =>
      _ChallengeLineupPitchWidgetState();
}

class _ChallengeLineupPitchWidgetState extends State<ChallengeLineupPitchWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _lineupController;
  bool? _reduceMotion;

  @override
  void initState() {
    super.initState();
    _lineupController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1680),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = AppAnimations.isReduced(context);
    if (_reduceMotion == reduceMotion) return;
    _reduceMotion = reduceMotion;
    _lineupController.duration = AppAnimations.duration(
      context,
      const Duration(milliseconds: 1680),
    );
    if (reduceMotion) {
      _lineupController
        ..stop()
        ..value = 1;
      return;
    }
    _lineupController.forward(from: 0);
  }

  @override
  void dispose() {
    _lineupController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tactics = widget.profile.tactics!;
    final positions = tactics.formation.positions;
    final Map<String, TeamMemberModel> membersById = {
      for (final member in widget.profile.roster) member.playerId: member,
    };
    final slotCount = math.min(positions.length, tactics.slots.length);
    final slotRevealOrder = List<int>.generate(slotCount, (slot) => slot)
      ..sort(
        (first, second) => positions[second].dy.compareTo(positions[first].dy),
      );

    return ClipRRect(
      borderRadius: BorderRadius.circular(16.r),
      child: AspectRatio(
        aspectRatio: 1.5,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;
            return Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: ChallengePitchMarkingsPainter(
                      isDark: Theme.of(context).brightness == Brightness.dark,
                    ),
                  ),
                ),
                AnimatedBuilder(
                  animation: _lineupController,
                  builder: (context, child) => Stack(
                    clipBehavior: Clip.none,
                    children: [
                      for (var slot = 0; slot < slotCount; slot++)
                        Positioned(
                          left: (1 - positions[slot].dy) * width - 31.w,
                          top: positions[slot].dx * height - 25.h,
                          child: ChallengeLineupPlayerPositionWidget(
                            progress: _playerProgress(
                              slotRevealOrder.indexOf(slot),
                              slotCount,
                            ),
                            member: switch (tactics.slots[slot]) {
                              final playerId? => membersById[playerId],
                              null => null,
                            },
                            isGoalkeeper: slot == 0,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  double _playerProgress(int index, int slotCount) {
    if (_reduceMotion == true || slotCount <= 1) return 1;
    final start = (0.04 + (index * 0.085)).clamp(0.0, 0.76);
    final end = (start + 0.24).clamp(0.0, 1.0);
    return Interval(
      start,
      end,
      curve: Curves.easeOutBack,
    ).transform(_lineupController.value);
  }
}

class ChallengePitchMarkingsPainter extends CustomPainter {
  const ChallengePitchMarkingsPainter({this.isDark = false});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final stripeHeight = size.height / 10;
    for (var stripe = 0; stripe < 10; stripe++) {
      canvas.drawRect(
        Rect.fromLTWH(0, stripe * stripeHeight, size.width, stripeHeight),
        Paint()
          ..color = isDark
              ? (stripe.isEven
                    ? AppColors.darkPitchBase
                    : AppColors.darkPitchStripe)
              : (stripe.isEven
                    ? AppColors.pitchGreen
                    : AppColors.pitchGreenDark),
      );
    }

    final linePaint = Paint()
      ..color = (isDark ? AppColors.darkPitchLine : AppColors.white).withValues(
        alpha: isDark ? 0.76 : 0.84,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final inset = size.shortestSide * 0.055;
    final field = Rect.fromLTRB(
      inset,
      inset,
      size.width - inset,
      size.height - inset,
    );
    final boxWidth = field.width * 0.12;
    final boxHeight = field.height * 0.54;
    final smallWidth = field.width * 0.045;
    final smallHeight = field.height * 0.28;
    canvas
      ..drawRect(field, linePaint)
      ..drawLine(
        Offset(size.width / 2, field.top),
        Offset(size.width / 2, field.bottom),
        linePaint,
      )
      ..drawCircle(
        Offset(size.width / 2, size.height / 2),
        size.height * 0.22,
        linePaint,
      )
      ..drawRect(
        Rect.fromLTWH(
          field.left,
          (size.height - boxHeight) / 2,
          boxWidth,
          boxHeight,
        ),
        linePaint,
      )
      ..drawRect(
        Rect.fromLTWH(
          field.right - boxWidth,
          (size.height - boxHeight) / 2,
          boxWidth,
          boxHeight,
        ),
        linePaint,
      )
      ..drawRect(
        Rect.fromLTWH(
          field.left,
          (size.height - smallHeight) / 2,
          smallWidth,
          smallHeight,
        ),
        linePaint,
      )
      ..drawRect(
        Rect.fromLTWH(
          field.right - smallWidth,
          (size.height - smallHeight) / 2,
          smallWidth,
          smallHeight,
        ),
        linePaint,
      );
  }

  @override
  bool shouldRepaint(covariant ChallengePitchMarkingsPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
