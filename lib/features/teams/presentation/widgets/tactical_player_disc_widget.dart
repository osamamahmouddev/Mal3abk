import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/utils/media_url.dart';

/// A jersey disc on the board. Drag it onto another disc, or tap two discs, to swap.
class TacticalPlayerDiscWidget extends StatelessWidget {
  const TacticalPlayerDiscWidget({
    required this.slot,
    required this.label,
    required this.name,
    this.avatarUrl,
    required this.isSelected,
    required this.isGoalkeeper,
    this.isEmptySlot = false,
    this.entranceProgress = 1,
    required this.onTap,
    required this.onSwap,
    super.key,
  });

  final int slot;
  final String label;
  final String name;
  final String? avatarUrl;
  final bool isSelected;
  final bool isGoalkeeper;
  final bool isEmptySlot;
  final double entranceProgress;
  final VoidCallback onTap;
  final void Function(int from, int to) onSwap;

  @override
  Widget build(BuildContext context) {
    final progress = entranceProgress.clamp(0.0, 1.0);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final darkEmpty = isDark && isEmptySlot;
    final disc = Opacity(
      opacity: progress,
      child: Transform.translate(
        offset: Offset(0, 18.h * (1 - entranceProgress)),
        child: Transform.scale(
          scale: 0.56 + (entranceProgress * 0.44),
          child: AnimatedScale(
            scale: isSelected ? 1.18 : 1,
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutBack,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40.r,
                  height: 40.r,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: darkEmpty
                        ? AppColors.darkPitchBase
                        : isGoalkeeper
                        ? AppColors.accentGold
                        : AppColors.brandRed,
                    shape: BoxShape.circle,
                    border: darkEmpty
                        ? null
                        : Border.all(
                            color: isSelected
                                ? AppColors.white
                                : AppColors.white.withValues(alpha: 0.6),
                            width: isSelected ? 3 : 2,
                          ),
                  ),
                  child: CustomPaint(
                    key: darkEmpty
                        ? const ValueKey('tactical-empty-slot-circle')
                        : null,
                    size: Size(40.r, 40.r),
                    foregroundPainter: darkEmpty
                        ? const _DashedOutlinePainter(
                            color: AppColors.accentGold,
                            isCircle: true,
                          )
                        : null,
                    child: _PlayerAvatar(
                      avatarUrl: avatarUrl,
                      label: label,
                      isGoalkeeper: isGoalkeeper,
                      isEmptySlot: isEmptySlot,
                      isDark: isDark,
                    ),
                  ),
                ),
                hSpace(2),
                SizedBox(
                  width: 72.w,
                  child: darkEmpty
                      ? CustomPaint(
                          key: const ValueKey('tactical-empty-slot-label'),
                          foregroundPainter: const _DashedOutlinePainter(
                            color: AppColors.accentGold,
                          ),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 5.w,
                              vertical: 2.h,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.goldLight,
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                            child: Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.font10Bold.copyWith(
                                color: AppColors.goldDark,
                              ),
                            ),
                          ),
                        )
                      : Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.font11Bold.copyWith(
                            color: AppColors.white,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return DragTarget<int>(
      onWillAcceptWithDetails: (details) => details.data != slot,
      onAcceptWithDetails: (details) {
        HapticFeedback.mediumImpact();
        onSwap(details.data, slot);
      },
      builder: (context, candidates, _) => LongPressDraggable<int>(
        data: slot,
        hapticFeedbackOnStart: true,
        feedback: Material(color: AppColors.transparent, child: disc),
        childWhenDragging: Opacity(opacity: 0.3, child: disc),
        child: GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact();
            onTap();
          },
          child: AnimatedOpacity(
            opacity: candidates.isEmpty ? 1 : 0.6,
            duration: const Duration(milliseconds: 120),
            child: disc,
          ),
        ),
      ),
    );
  }
}

class _PlayerAvatar extends StatelessWidget {
  const _PlayerAvatar({
    required this.avatarUrl,
    required this.label,
    required this.isGoalkeeper,
    required this.isEmptySlot,
    required this.isDark,
  });

  final String? avatarUrl;
  final String label;
  final bool isGoalkeeper;
  final bool isEmptySlot;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    if (isEmptySlot) {
      return Icon(
        Icons.add_rounded,
        size: 24.r,
        color: isEmptySlot && isDark
            ? AppColors.accentGold
            : isGoalkeeper
            ? AppColors.brandSurface
            : AppColors.white,
      );
    }

    final url = MediaUrl.resolve(avatarUrl);
    final fallback = Text(
      label,
      style: AppTextStyles.font13SemiBold.copyWith(
        color: isGoalkeeper ? AppColors.brandSurface : AppColors.white,
      ),
    );

    if (url == null || url.isEmpty) return fallback;

    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: url,
        width: 40.r,
        height: 40.r,
        fit: BoxFit.cover,
        placeholder: (_, _) => fallback,
        errorWidget: (_, _, _) => fallback,
      ),
    );
  }
}

class _DashedOutlinePainter extends CustomPainter {
  const _DashedOutlinePainter({required this.color, this.isCircle = false});

  final Color color;
  final bool isCircle;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final path = Path();
    if (isCircle) {
      path.addOval(rect.deflate(1));
    } else {
      path.addRRect(
        RRect.fromRectAndRadius(rect.deflate(0.7), const Radius.circular(6)),
      );
    }

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final metric in path.computeMetrics()) {
      const dashLength = 4.0;
      const gapLength = 3.0;
      for (
        var distance = 0.0;
        distance < metric.length;
        distance += dashLength + gapLength
      ) {
        final end = (distance + dashLength).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedOutlinePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.isCircle != isCircle;
}
