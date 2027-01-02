import 'package:easy_localization/easy_localization.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/utils/cairo_time.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../../../../core/widgets/soccer_ball_icon_widget.dart';
import 'internal_game_info_pill_widget.dart';
import '../../data/models/internal_game_model.dart';

class InternalGameInfoWidget extends StatefulWidget {
  const InternalGameInfoWidget({required this.game, super.key});
  final InternalGameModel game;

  @override
  State<InternalGameInfoWidget> createState() => InternalGameInfoWidgetState();
}

class InternalGameInfoWidgetState extends State<InternalGameInfoWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController ballBounceController;

  @override
  void initState() {
    super.initState();
    ballBounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 760),
    )..forward();
  }

  @override
  void dispose() {
    ballBounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final start = CairoTime.fromUtc(widget.game.startsAtUtc);
    final date = CairoTime.dayAndTime(
      widget.game.startsAtUtc,
      context.locale.languageCode,
    );
    return CustomCardWidget(
      backgroundColor: AppColors.brandSurface,
      borderColor: AppColors.brandSurface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'internal_games.kickoff'.tr(context: context),
                      style: AppTextStyles.font12Regular.copyWith(
                        color: AppColors.onNavyMuted,
                      ),
                    ),
                    hSpace(3),
                    Text(
                      TimeOfDay.fromDateTime(start).format(context),
                      style: AppTextStyles.font28Bold.copyWith(
                        color: AppColors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 58.r,
                height: 58.r,
                decoration: BoxDecoration(
                  color: AppColors.white10,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.white30),
                ),
                child: AnimatedBuilder(
                  animation: ballBounceController,
                  child: SoccerBallIconWidget(size: 34.r),
                  builder: (context, child) {
                    final bounce = math.sin(
                      math.pi * ballBounceController.value,
                    );
                    return Transform.translate(
                      offset: Offset(0, -8.h * bounce),
                      child: Transform.scale(
                        scale: 0.96 + (0.04 * bounce),
                        child: child,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          hSpace(10),
          Text(
            widget.game.title,
            style: AppTextStyles.font18Bold.copyWith(color: AppColors.white),
          ),
          hSpace(5),
          Text(
            date,
            style: AppTextStyles.font13Regular.copyWith(
              color: AppColors.onNavyMuted,
            ),
          ),
          hSpace(10),
          Wrap(
            spacing: 7.w,
            runSpacing: 7.h,
            children: [
              InternalGameInfoPillWidget(
                text: 'internal_games.status_${widget.game.status}'.tr(
                  context: context,
                ),
                icon: Icons.event_available_rounded,
              ),
              if (widget.game.location case final location?
                  when location.trim().isNotEmpty)
                InternalGameInfoPillWidget(
                  text: location,
                  icon: Icons.location_on_outlined,
                ),
            ],
          ),
          hSpace(9),
          Text(
            'internal_games.deadline_at'.tr(
              context: context,
              args: [
                CairoTime.dayAndTime(
                  widget.game.responseDeadlineUtc,
                  context.locale.languageCode,
                ),
              ],
            ),
            style: AppTextStyles.font12Regular.copyWith(
              color: AppColors.onNavyMuted,
            ),
          ),
          hSpace(7),
          Text(
            'internal_games.booking_note'.tr(context: context),
            style: AppTextStyles.font12Regular.copyWith(
              color: AppColors.onNavyMuted,
            ),
          ),
          if (widget.game.cancellationReason case final reason?) ...[
            hSpace(7),
            Text(
              reason,
              style: AppTextStyles.font13Regular.copyWith(
                color: AppColors.white,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
