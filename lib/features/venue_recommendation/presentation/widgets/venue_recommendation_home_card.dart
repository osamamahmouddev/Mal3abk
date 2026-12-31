import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/animations/app_animations.dart';
import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';

class VenueRecommendationHomeCard extends StatefulWidget {
  const VenueRecommendationHomeCard({super.key});

  @override
  State<VenueRecommendationHomeCard> createState() =>
      _VenueRecommendationHomeCardState();
}

const _recommendedVenueUrl =
    'https://mal3abk-venue.vercel.app/register?mode=recommend';

class _VenueRecommendationHomeCardState
    extends State<VenueRecommendationHomeCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool? _reduceMotion;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = AppAnimations.isReduced(context);
    if (reduced == _reduceMotion) return;
    _reduceMotion = reduced;
    if (reduced) {
      _controller.stop();
      _controller.value = 0;
    } else {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'home.recommend_venue_title'.tr(),
      child: GestureDetector(
        onTap: () async {
          final opened = await launchUrl(
            Uri.parse(_recommendedVenueUrl),
            mode: LaunchMode.externalApplication,
          );
          if (!opened && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('common.link_open_failed'.tr())),
            );
          }
        },
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) => CustomPaint(
              foregroundPainter: _GlowBorderPainter(
                progress: _controller.value,
                reduced: _reduceMotion ?? false,
              ),
              child: child,
            ),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.brandNavy, Color(0xFF102B52)],
                ),
                borderRadius: BorderRadius.circular(30.r),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.navyShadow30,
                    blurRadius: 18,
                    offset: Offset(0, 9),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 40.w,
                    height: 40.w,
                    decoration: BoxDecoration(
                      color: AppColors.accentGold,
                      borderRadius: BorderRadius.circular(13.r),
                    ),
                    child: const Icon(
                      Icons.add_location_alt_rounded,
                      color: AppColors.brandNavy,
                      size: 22,
                    ),
                  ),
                  vSpace(14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'home.recommend_venue_title'.tr(),
                          style: AppTextStyles.font15Bold.copyWith(
                            color: AppColors.white,
                          ),
                        ),
                        hSpace(4),
                        Text(
                          'home.recommend_venue_subtitle'.tr(),
                          style: AppTextStyles.font12Regular.copyWith(
                            color: AppColors.onNavyMuted,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: AppColors.white,
                    size: 17,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlowBorderPainter extends CustomPainter {
  const _GlowBorderPainter({required this.progress, required this.reduced});

  final double progress;
  final bool reduced;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final radius = 30.r;
    final borderPath = Path()
      ..addRRect(
        RRect.fromRectAndRadius(rect.deflate(1.5.w), Radius.circular(radius)),
      );
    final basePaint = Paint()
      ..color = AppColors.white.withValues(alpha: .16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2.w;
    canvas.drawPath(borderPath, basePaint);

    final shader = SweepGradient(
      transform: GradientRotation(reduced ? 0 : progress * math.pi * 2),
      colors: const [
        Colors.transparent,
        AppColors.accentGold,
        AppColors.brandRed,
        Colors.transparent,
      ],
      stops: const [0, .32, .55, 1],
    ).createShader(rect);
    final paint = Paint()
      ..shader = shader
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4.w
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.deflate(1.2.w), Radius.circular(radius)),
      paint,
    );

    if (!reduced) {
      final metric = borderPath.computeMetrics().first;
      final point = metric
          .getTangentForOffset(metric.length * progress)!
          .position;
      for (var index = 8; index >= 1; index--) {
        final trailProgress = (progress - index * .004).remainder(1.0);
        final trailOffset =
            (trailProgress < 0 ? trailProgress + 1 : trailProgress) *
            metric.length;
        final trailPoint = metric.getTangentForOffset(trailOffset)!.position;
        final tailPaint = Paint()
          ..color = AppColors.accentGold.withValues(
            alpha: .44 * (1 - index / 9),
          )
          ..maskFilter = MaskFilter.blur(
            BlurStyle.normal,
            (4.2 - index * .35).r,
          );
        canvas.drawCircle(trailPoint, (6.8 - index * .48).r, tailPaint);
      }

      final glow = Paint()
        ..shader = const RadialGradient(
          colors: [AppColors.white, AppColors.accentGold, Colors.transparent],
        ).createShader(Rect.fromCircle(center: point, radius: 13.r))
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 4.r);
      canvas.drawCircle(point, 9.r, glow);

      final core = Paint()..color = AppColors.white;
      canvas.drawCircle(point, 2.2.r, core);
    }
  }

  @override
  bool shouldRepaint(covariant _GlowBorderPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.reduced != reduced;
}
