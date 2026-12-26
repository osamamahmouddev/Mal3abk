import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../styles/app_colors.dart';
import 'app_animations.dart';

/// A non-blocking, three-touch football loading indicator.
/// Each arc is produced by gravity, with a lower launch speed after impact.
class BallLoader extends StatefulWidget {
  const BallLoader({super.key, this.size = 32, this.active = true});

  final double size;
  final bool active;

  @override
  State<BallLoader> createState() => _BallLoaderState();
}

class _BallLoaderState extends State<BallLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _height = AnimationController.unbounded(
    vsync: this,
  )..addListener(_onTick);
  double _launchSpeed = -360;
  bool _lifted = false;
  bool _queued = false;
  int _impact = 0;
  bool _reduced = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _start();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final wasReduced = _reduced;
    _reduced = AppAnimations.isReduced(context);
    if (_reduced) {
      _height.stop();
    } else if (wasReduced) {
      _start();
    }
  }

  @override
  void didUpdateWidget(BallLoader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.active || _reduced) {
      _height.stop();
    } else if (!oldWidget.active) {
      _start();
    }
  }

  void _start() {
    if (!widget.active || _reduced) return;
    _lifted = false;
    _height.animateWith(GravitySimulation(1800, 0, 100000, _launchSpeed));
  }

  void _onTick() {
    if (_height.value < -1) _lifted = true;
    if (!_lifted || _height.value < 0 || _queued) return;
    _queued = true;
    _height.stop();
    _height.value = 0;
    _impact++;
    _launchSpeed = _impact >= 3 ? -360 : _launchSpeed * .68;
    if (_impact >= 3) _impact = 0;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _queued = false;
      if (mounted) _start();
    });
  }

  @override
  void dispose() {
    _height.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final diameter = widget.size.r;
    return IgnorePointer(
      child: RepaintBoundary(
        child: SizedBox(
          width: diameter * 1.6,
          height: diameter * 2.6,
          child: AnimatedBuilder(
            animation: _height,
            builder: (context, _) {
              final lift = _reduced
                  ? 0.0
                  : (-_height.value).clamp(0.0, diameter * 1.5);
              final impactScale = lift < diameter * .16 && !_reduced ? .9 : 1.0;
              return Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Positioned(
                    bottom: 3.h,
                    child: Opacity(
                      opacity: .28 * (1 - lift / (diameter * 2)),
                      child: Container(
                        width: diameter * (1 - lift / (diameter * 3)),
                        height: 5.h,
                        decoration: const BoxDecoration(
                          color: AppColors.brandNavy,
                          borderRadius: BorderRadius.all(Radius.circular(100)),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 7.h + lift,
                    child: Transform.rotate(
                      angle: _reduced ? 0 : lift / diameter * math.pi,
                      child: Transform.scale(
                        scaleX: 1 / impactScale,
                        scaleY: impactScale,
                        child: Icon(
                          Icons.sports_soccer,
                          size: diameter,
                          color: AppColors.brandNavy,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
