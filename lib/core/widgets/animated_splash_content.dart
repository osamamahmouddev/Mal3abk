import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lottie/lottie.dart';

import '../animations/app_animations.dart';
import '../styles/app_assets.dart';
import '../styles/app_colors.dart';

class AnimatedSplashContent extends StatefulWidget {
  const AnimatedSplashContent({super.key});

  @override
  State<AnimatedSplashContent> createState() => _AnimatedSplashContentState();
}

class _AnimatedSplashContentState extends State<AnimatedSplashContent>
    with TickerProviderStateMixin {
  static const _introDuration = Duration(milliseconds: 4000);

  late final AnimationController introController;
  late final AnimationController snowController;
  late final AnimationController ballLottieController;

  @override
  void initState() {
    super.initState();
    introController = AnimationController(vsync: this, duration: _introDuration)
      ..forward();
    snowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    );
    ballLottieController = AnimationController(vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppAnimations.isReduced(context)) {
      introController.value = 1;
      snowController.stop();
      snowController.value = 0;
      ballLottieController.stop();
      ballLottieController.value = 0;
    } else if (!snowController.isAnimating) {
      snowController.repeat();
      if (ballLottieController.duration != null &&
          !ballLottieController.isAnimating) {
        ballLottieController.repeat();
      }
    }
  }

  @override
  void dispose() {
    introController.dispose();
    snowController.dispose();
    ballLottieController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge([
      introController,
      snowController,
      ballLottieController,
    ]),
    builder: (context, _) => LayoutBuilder(
      builder: (context, constraints) {
        final progress = introController.value;
        final contentWidth = math.min(constraints.maxWidth, 360.w);
        final letterProgress = _phase(progress, .03, .38);
        final letterPosition = letterProgress * 5;
        final completedLetters = letterPosition.floor().clamp(0, 5);
        final withinLetter = letterPosition - completedLetters;
        final activeLetterProgress = Curves.easeOutCubic.transform(
          (withinLetter / .72).clamp(0, 1),
        );
        final wordmarkReveal = letterProgress >= 1
            ? 1.0
            : (completedLetters + activeLetterProgress) / 5;

        final wordmarkWidth = 160.w;
        final wordmarkImageHeight = wordmarkWidth * .6;
        final wordmarkCropTop = wordmarkImageHeight * (338 / 960);
        final wordmarkHeight = wordmarkImageHeight * ((714 - 338) / 960);
        const behDotCenterXFraction = ((613 + 677) / 2) / 1600;
        const behDotCenterYFraction = ((650 + 714) / 2) / 960;
        final ballSize = 14.r;
        final wordmarkLeft = (contentWidth - wordmarkWidth) / 2;
        final ballStop =
            wordmarkLeft + wordmarkWidth * behDotCenterXFraction - ballSize / 2;
        final ballTargetTop =
            wordmarkImageHeight * behDotCenterYFraction -
            wordmarkCropTop -
            ballSize / 2 +
            5.h;

        final ballProgress = Curves.easeInOutCubic.transform(
          _phase(progress, .43, .70),
        );
        final ballIsOnItsWay = progress >= .43;
        final ballStart = contentWidth + ballSize;
        final ballLeft = ballStart + (ballStop - ballStart) * ballProgress;
        final ballBounce =
            -math.sin(ballProgress * math.pi * 4) *
            12.r *
            (1 - ballProgress * .5);

        final logoDrop = Curves.easeOutBack.transform(
          _phase(progress, .73, .94),
        );
        final logoOffsetY = 8.h - 132.h * (1 - logoDrop);
        final impactProgress = _phase(progress, .91, 1);
        final logoVisibility =
            _phase(progress, .65, .72) * (1 - impactProgress);

        return Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(painter: _SnowPainter(progress: snowController.value)),
            Center(
              child: Transform.translate(
                offset: Offset(0, -24.h),
                child: SizedBox(
                  width: contentWidth,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 150.w,
                        height: 118.h,
                        child: Stack(
                          alignment: Alignment.center,
                          clipBehavior: Clip.none,
                          children: [
                            CustomPaint(
                              size: Size(150.w, 118.h),
                              painter: _ImpactDustPainter(
                                progress: impactProgress,
                              ),
                            ),
                            Opacity(
                              opacity: logoVisibility,
                              child: Transform.translate(
                                offset: Offset(0, logoOffsetY),
                                child: Transform.scale(
                                  scale: .94 + .06 * logoDrop,
                                  child: Image.asset(
                                    AppAssets.iconMark512,
                                    width: 136.w,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                            ),
                            CustomPaint(
                              size: Size(150.w, 118.h),
                              painter: _LogoShatterPainter(
                                progress: impactProgress,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 4.h),
                      SizedBox(
                        width: contentWidth,
                        height: wordmarkHeight,
                        child: Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.center,
                          children: [
                            Semantics(
                              label: 'ملعبك',
                              child: ExcludeSemantics(
                                child: ClipRect(
                                  clipper: _WordmarkRevealClipper(
                                    progress: wordmarkReveal,
                                  ),
                                  child: SizedBox(
                                    key: const ValueKey('splash-wordmark'),
                                    width: wordmarkWidth,
                                    height: wordmarkHeight,
                                    child: OverflowBox(
                                      alignment: Alignment.topCenter,
                                      minWidth: wordmarkWidth,
                                      maxWidth: wordmarkWidth,
                                      minHeight: wordmarkImageHeight,
                                      maxHeight: wordmarkImageHeight,
                                      child: Transform.translate(
                                        offset: Offset(0, -wordmarkCropTop),
                                        child: Image.asset(
                                          AppAssets.wordmarkWhite,
                                          width: wordmarkWidth,
                                          height: wordmarkImageHeight,
                                          fit: BoxFit.fill,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            if (ballIsOnItsWay)
                              Positioned(
                                left: ballLeft,
                                top: ballTargetTop + ballBounce,
                                child: Lottie.asset(
                                  AppAssets.homeSoccerBallLottie,
                                  key: const ValueKey('splash-ball-lottie'),
                                  controller: ballLottieController,
                                  onLoaded: (composition) {
                                    ballLottieController.duration =
                                        composition.duration * 1.5;
                                    if (!AppAnimations.isReduced(context) &&
                                        !ballLottieController.isAnimating) {
                                      ballLottieController.repeat();
                                    }
                                  },
                                  width: ballSize,
                                  height: ballSize,
                                  fit: BoxFit.contain,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}

class _WordmarkRevealClipper extends CustomClipper<Rect> {
  const _WordmarkRevealClipper({required this.progress});

  final double progress;

  @override
  Rect getClip(Size size) {
    const visibleStartFraction = 189 / 1600;
    const visibleEndFraction = 1418 / 1600;
    final visibleWidth =
        size.width * (visibleEndFraction - visibleStartFraction);
    final right = size.width * visibleEndFraction;
    final revealWidth = visibleWidth * progress.clamp(0, 1);
    return Rect.fromLTWH(right - revealWidth, 0, revealWidth, size.height);
  }

  @override
  bool shouldReclip(covariant _WordmarkRevealClipper oldClipper) =>
      oldClipper.progress != progress;
}

class _LogoShatterPainter extends CustomPainter {
  const _LogoShatterPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;

    final origin = Offset(size.width / 2, size.height * .48);
    final colors = [AppColors.white, AppColors.brandRed, AppColors.goldBorder];
    for (var index = 0; index < 13; index++) {
      final angle = (math.pi * 2 * index / 13) + .2;
      final distance = (10 + (index % 4) * 6) * progress;
      final center = origin.translate(
        math.cos(angle) * distance,
        math.sin(angle) * distance,
      );
      final halfWidth = (2 + index % 3).toDouble() * (1 - progress * .3);
      final length = (4 + index % 4).toDouble() * (1 - progress * .3);
      final perpendicular = Offset(-math.sin(angle), math.cos(angle));
      final forward = Offset(math.cos(angle), math.sin(angle));
      final shard = Path()
        ..moveTo(
          center.dx - perpendicular.dx * halfWidth,
          center.dy - perpendicular.dy * halfWidth,
        )
        ..lineTo(
          center.dx + perpendicular.dx * halfWidth,
          center.dy + perpendicular.dy * halfWidth,
        )
        ..lineTo(
          center.dx + forward.dx * length,
          center.dy + forward.dy * length,
        )
        ..close();
      canvas.drawPath(
        shard,
        Paint()
          ..color = colors[index % colors.length].withValues(
            alpha: .82 * (1 - progress * .45),
          ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LogoShatterPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

double _phase(double progress, double start, double end) =>
    ((progress - start) / (end - start)).clamp(0, 1).toDouble();

class _SnowPainter extends CustomPainter {
  const _SnowPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.white.withValues(alpha: .33);
    for (var index = 0; index < 26; index++) {
      final seed = index * 17.31;
      final x = (math.sin(seed) * .5 + .5) * size.width;
      final phase = (progress + index / 26) % 1;
      final y = phase * size.height;
      final drift = math.sin(phase * math.pi * 2 + seed) * 7;
      canvas.drawCircle(
        Offset(x + drift, y),
        (index % 3 + 1).toDouble(),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SnowPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _ImpactDustPainter extends CustomPainter {
  const _ImpactDustPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;

    final origin = Offset(size.width / 2, size.height * .78);
    final fade = 1 - Curves.easeOut.transform(progress);
    final dustPaint = Paint()
      ..color = AppColors.onNavyMuted.withValues(alpha: .48 * fade)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 5.r);
    final dustRadius = (10 + 42 * progress).r;
    canvas.drawOval(
      Rect.fromCenter(
        center: origin.translate(0, 2.r),
        width: dustRadius * 2.4,
        height: dustRadius * .65,
      ),
      dustPaint,
    );

    for (var index = 0; index < 12; index++) {
      final angle = math.pi * 2 * index / 12;
      final travel =
          (14 + (index % 4) * 7) * Curves.easeOut.transform(progress);
      final offset = Offset(
        math.cos(angle) * travel,
        math.sin(angle) * travel - 7 * progress,
      );
      final particlePaint = Paint()
        ..color = AppColors.white.withValues(alpha: .65 * fade);
      canvas.drawCircle(
        origin.translate(offset.dx, offset.dy),
        (1.5 + (index % 3) * .6) * (1 - progress * .3),
        particlePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ImpactDustPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
