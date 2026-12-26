import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lottie/lottie.dart';

import '../../../../core/animations/app_animations.dart';
import '../../../../core/styles/app_assets.dart';

/// A quiet, decorative ball that follows the pitch lines on the welcome screen.
class WelcomeBallAnimationWidget extends StatefulWidget {
  const WelcomeBallAnimationWidget({super.key});

  @override
  State<WelcomeBallAnimationWidget> createState() =>
      _WelcomeBallAnimationWidgetState();
}

class _WelcomeBallAnimationWidgetState extends State<WelcomeBallAnimationWidget>
    with SingleTickerProviderStateMixin {
  final math.Random random = math.Random();

  late final AnimationController controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  )..addStatusListener(_handleAnimationStatus);

  late Animation<AlignmentGeometry> alignment = _createPath();

  late Animation<double> rotation = Tween<double>(
    begin: 0,
    end: math.pi * 4,
  ).animate(controller);

  bool reduceMotion = false;

  Animation<AlignmentGeometry> _createPath() {
    final points = <Alignment>[
      Alignment(_randomX(), -1.16),
      Alignment(_randomX(), -0.62),
      Alignment(_randomX(), -0.08),
      Alignment(_randomX(), 0.48),
      Alignment(_randomX(), 1.16),
    ];

    return TweenSequence<AlignmentGeometry>([
      for (var index = 0; index < points.length - 1; index++)
        TweenSequenceItem<AlignmentGeometry>(
          tween: AlignmentTween(
            begin: points[index],
            end: points[index + 1],
          ).chain(CurveTween(curve: Curves.easeInOutSine)),
          weight: 1,
        ),
    ]).animate(controller);
  }

  double _randomX() => random.nextDouble() * 1.5 - 0.75;

  void _handleAnimationStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || reduceMotion || !mounted) return;

    alignment = _createPath();
    rotation = Tween<double>(
      begin: rotation.value,
      end: rotation.value + (random.nextBool() ? 1 : -1) * math.pi * 4,
    ).animate(controller);
    controller
      ..duration = Duration(seconds: 10 + random.nextInt(7))
      ..forward(from: 0);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextReduceMotion = AppAnimations.isReduced(context);
    if (nextReduceMotion) {
      reduceMotion = true;
      controller
        ..stop()
        ..value = 0.5;
    } else if (reduceMotion || !controller.isAnimating) {
      reduceMotion = false;
      alignment = _createPath();
      controller
        ..duration = Duration(seconds: 10 + random.nextInt(7))
        ..forward(from: 0);
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: RepaintBoundary(
          child: AnimatedBuilder(
            animation: controller,
            child: Lottie.asset(
              AppAssets.homeSoccerBallLottie,
              width: 64.r,
              height: 64.r,
              fit: BoxFit.contain,
              animate: !reduceMotion,
              repeat: true,
            ),
            builder: (context, ball) => Align(
              alignment: alignment.value,
              child: Opacity(
                opacity: 0.48,
                child: Transform.rotate(angle: rotation.value, child: ball),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
