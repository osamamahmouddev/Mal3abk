import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../animations/app_animations.dart';
import '../app/app_spaces.dart';
import '../styles/app_colors.dart';
import '../styles/app_text_styles.dart';
import 'glow_border_painter.dart';

/// A navy button with a light running around its border, for an offer worth
/// noticing. The light stands still when animations are turned off.
class GlowBorderCardWidget extends StatefulWidget {
  const GlowBorderCardWidget({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  State<GlowBorderCardWidget> createState() => _GlowBorderCardWidgetState();
}

class _GlowBorderCardWidgetState extends State<GlowBorderCardWidget>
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
      label: widget.title,
      child: GestureDetector(
        onTap: widget.onTap,
        // The light repaints every frame; the page around it does not.
        child: RepaintBoundary(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) => CustomPaint(
              foregroundPainter: GlowBorderPainter(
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
                    child: Icon(
                      widget.icon,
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
                          widget.title,
                          style: AppTextStyles.font15Bold.copyWith(
                            color: AppColors.white,
                          ),
                        ),
                        hSpace(4),
                        Text(
                          widget.subtitle,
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
