import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../animations/app_animations.dart';
import 'brand_wordmark_widget.dart';

/// Gives the full Mal3abk wordmark a short, one-time entrance animation.
///
/// The animation is deliberately limited to the logo entrance and honors the
/// operating system's Reduce Motion setting.
class AnimatedBrandWordmarkWidget extends StatefulWidget {
  const AnimatedBrandWordmarkWidget({
    super.key,
    this.isDarkBackground = false,
    this.height,
    this.duration = AppAnimations.hero,
  });

  final bool isDarkBackground;
  final double? height;
  final Duration duration;

  @override
  State<AnimatedBrandWordmarkWidget> createState() =>
      _AnimatedBrandWordmarkWidgetState();
}

class _AnimatedBrandWordmarkWidgetState
    extends State<AnimatedBrandWordmarkWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppAnimations.isReduced(context)) {
      _controller
        ..stop()
        ..value = 1;
    } else if (!_controller.isAnimating && !_controller.isCompleted) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final height = widget.height ?? 52.h;

    return AnimatedBuilder(
      animation: _controller,
      child: BrandWordmarkWidget(
        isDarkBackground: widget.isDarkBackground,
        height: height,
      ),
      builder: (context, child) {
        final progress = Curves.easeOutCubic.transform(_controller.value);
        final scale = AppAnimations.isReduced(context)
            ? 1.0
            : 0.94 + (0.06 * Curves.easeOutBack.transform(progress));

        return Opacity(
          opacity: progress,
          child: Transform.scale(
            scale: scale,
            child: SizedBox(height: height, child: child),
          ),
        );
      },
    );
  }
}
