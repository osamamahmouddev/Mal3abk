import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../animations/app_animations.dart';
import '../styles/app_colors.dart';
import 'spinning_ball_widget.dart';

class Mal3abakLoadingWidget extends StatefulWidget {
  const Mal3abakLoadingWidget({super.key, this.horizontalMovement = false});

  final bool horizontalMovement;

  @override
  State<Mal3abakLoadingWidget> createState() => _Mal3abakLoadingWidgetState();
}

class _Mal3abakLoadingWidgetState extends State<Mal3abakLoadingWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  bool reducedMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    reducedMotion = AppAnimations.isReduced(context);
    _updateMovement();
  }

  @override
  void didUpdateWidget(Mal3abakLoadingWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.horizontalMovement != widget.horizontalMovement) {
      _updateMovement();
    }
  }

  void _updateMovement() {
    if (!widget.horizontalMovement || reducedMotion) {
      controller
        ..stop()
        ..value = 0.5;
      return;
    }
    if (!controller.isAnimating) controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ball = TickerMode(
      enabled: !reducedMotion,
      child: SpinningBallWidget(
        size: 16.r,
        patternColor: AppColors.brandSurface,
      ),
    );

    if (!widget.horizontalMovement) {
      return Align(widthFactor: 1, heightFactor: 1, child: ball);
    }

    return Container(
      width: 40.r,
      height: 24.r,
      alignment: Alignment.center,
      child: AnimatedBuilder(
        animation: controller,
        child: ball,
        builder: (context, child) {
          final easedProgress = Curves.easeInOutSine.transform(
            controller.value,
          );
          final horizontalOffset = reducedMotion
              ? 0.0
              : (easedProgress * 2 - 1) * 10.r;
          return Transform.translate(
            offset: Offset(horizontalOffset, 0),
            child: child,
          );
        },
      ),
    );
  }
}
