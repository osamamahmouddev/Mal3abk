import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../app/app_spaces.dart';
import '../styles/app_colors.dart';
import '../styles/app_text_styles.dart';
import 'ball_loader_widget.dart';
import 'pitch_line_draw_widget.dart';
import 'scoreboard_flip_widget.dart';
import 'turf_shimmer.dart';

/// Standalone preview for Stage A. It is intentionally not added to app routes.
class FootballMotionDemoScreen extends StatelessWidget {
  const FootballMotionDemoScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.pageBackground,
    appBar: AppBar(title: Text('motion.demo.title'.tr())),
    body: ListView(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
      children: [
        Text('motion.demo.ball'.tr(), style: AppTextStyles.font18Bold),
        const Center(child: BallLoader()),
        hSpace(16),
        Text('motion.demo.pitch'.tr(), style: AppTextStyles.font18Bold),
        const Center(child: PitchLineDraw()),
        hSpace(16),
        Text('motion.demo.scoreboard'.tr(), style: AppTextStyles.font18Bold),
        Center(
          child: ScoreboardFlip(
            value: '03:02',
            style: AppTextStyles.font24Bold.copyWith(color: AppColors.white),
            tileColor: AppColors.brandSurface,
          ),
        ),
        hSpace(16),
        Text('motion.demo.turf'.tr(), style: AppTextStyles.font18Bold),
        TurfShimmer(
          child: Container(
            height: 80.h,
            decoration: BoxDecoration(
              color: AppColors.lightSurface,
              borderRadius: BorderRadius.circular(12.r),
            ),
          ),
        ),
      ],
    ),
  );
}
