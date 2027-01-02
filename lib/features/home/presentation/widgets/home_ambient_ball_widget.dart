import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lottie/lottie.dart';

import '../../../../core/styles/app_assets.dart';

/// A softly faded football that drifts inside the home hero header.
///
/// The hero places this above its navy background and below its copy and card.
class HomeAmbientBallWidget extends StatefulWidget {
  const HomeAmbientBallWidget({required this.reduceMotion, super.key});

  final bool reduceMotion;

  @override
  State<HomeAmbientBallWidget> createState() => _HomeAmbientBallWidgetState();
}

class _HomeAmbientBallWidgetState extends State<HomeAmbientBallWidget>
    with SingleTickerProviderStateMixin {
  static const _ballSize = 58.0;
  static const _edgePadding = 12.0;
  static const _pathPointCount = 7;

  late final AnimationController _controller;
  late List<Offset> _waypoints;

  @override
  void initState() {
    super.initState();
    _waypoints = _createWaypoints();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 19),
    )..addStatusListener(_handleAnimationStatus);
    if (!widget.reduceMotion) _controller.forward();
  }

  @override
  void didUpdateWidget(covariant HomeAmbientBallWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reduceMotion == widget.reduceMotion) return;
    if (widget.reduceMotion) {
      _controller.stop();
      _controller.value = 0.5;
    } else {
      _waypoints = _createWaypoints();
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller
      ..removeStatusListener(_handleAnimationStatus)
      ..dispose();
    super.dispose();
  }

  void _handleAnimationStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || widget.reduceMotion) return;
    _waypoints = _createWaypoints();
    _controller.forward(from: 0);
  }

  List<Offset> _createWaypoints() {
    final random = math.Random();
    return List<Offset>.generate(
      _pathPointCount,
      (index) => Offset(random.nextDouble(), index / (_pathPointCount - 1)),
      growable: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final travelX = math.max(
              0.0,
              constraints.maxWidth - _ballSize.r - (_edgePadding * 2).w,
            );
            final travelY = math.max(
              0.0,
              constraints.maxHeight - _ballSize.r - (_edgePadding * 2).h,
            );

            return AnimatedBuilder(
              animation: _controller,
              child: Lottie.asset(
                AppAssets.homeSoccerBallLottie,
                width: _ballSize.r,
                height: _ballSize.r,
                fit: BoxFit.contain,
                animate: !widget.reduceMotion,
                repeat: true,
              ),
              builder: (context, ball) {
                final position = _positionAt(_controller.value);
                final fadeIn = (_controller.value * 5).clamp(0.0, 1.0);
                final fadeOut = ((1 - _controller.value) * 5).clamp(0.0, 1.0);
                final opacity = widget.reduceMotion
                    ? 0.28
                    : 0.28 * math.min(fadeIn, fadeOut);

                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: _edgePadding.w + (position.dx * travelX),
                      top: _edgePadding.h + (position.dy * travelY),
                      child: Opacity(opacity: opacity, child: ball),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Offset _positionAt(double progress) {
    if (widget.reduceMotion) return _waypoints[_pathPointCount ~/ 3];

    final scaledProgress = progress.clamp(0.0, 1.0) * (_pathPointCount - 1);
    final segment = math.min(scaledProgress.floor(), _pathPointCount - 2);
    final segmentProgress = Curves.easeInOutSine.transform(
      scaledProgress - segment,
    );
    return Offset.lerp(
      _waypoints[segment],
      _waypoints[segment + 1],
      segmentProgress,
    )!;
  }
}
