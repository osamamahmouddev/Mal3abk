import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/animations/app_animations.dart';
import '../../../../core/widgets/soccer_ball_icon_widget.dart';

class InternalGameCardBallWidget extends StatelessWidget {
  const InternalGameCardBallWidget({super.key});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween<double>(begin: 0, end: 1),
    duration: AppAnimations.duration(
      context,
      const Duration(milliseconds: 760),
    ),
    curve: Curves.bounceOut,
    builder: (context, progress, child) => Transform.translate(
      offset: Offset(0, -10.h * (1 - progress)),
      child: Transform.rotate(
        angle: .38 * (1 - progress),
        child: Transform.scale(scale: .78 + (.22 * progress), child: child),
      ),
    ),
    child: SoccerBallIconWidget(size: 42.r),
  );
}
