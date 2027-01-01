import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/animations/turf_shimmer_widget.dart';
import '../../../../core/app/app_spaces.dart';

/// Mirrors the team picker, progress and invite cards while squad data loads.
class SquadPromoSkeletonWidget extends StatelessWidget {
  const SquadPromoSkeletonWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final block = BoxDecoration(
      color: colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(10.r),
    );

    return TurfShimmerWidget(
      child: Column(
        children: [
          Container(
            height: 82.h,
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(color: colorScheme.outlineVariant),
            ),
            padding: EdgeInsets.all(16.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(width: 110.w, height: 14.h, decoration: block),
                hSpace(10),
                Container(height: 22.h, decoration: block),
              ],
            ),
          ),
          hSpace(12),
          Container(
            height: 138.h,
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(color: colorScheme.outlineVariant),
            ),
            padding: EdgeInsets.all(16.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: AlignmentDirectional.center,
                  child: Container(
                    width: 105.w,
                    height: 16.h,
                    decoration: block,
                  ),
                ),
                hSpace(18),
                Row(
                  children: [
                    for (var index = 0; index < 2; index++) ...[
                      if (index > 0) vSpace(12),
                      Expanded(
                        child: Column(
                          children: [
                            Container(height: 28.h, decoration: block),
                            hSpace(8),
                            Container(height: 10.h, decoration: block),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          hSpace(12),
          Container(
            height: 154.h,
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(color: colorScheme.outlineVariant),
            ),
            padding: EdgeInsets.all(16.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: AlignmentDirectional.center,
                  child: Container(
                    width: 135.w,
                    height: 16.h,
                    decoration: block,
                  ),
                ),
                hSpace(10),
                Container(height: 12.h, decoration: block),
                hSpace(7),
                Container(width: 210.w, height: 12.h, decoration: block),
                hSpace(14),
                Container(height: 42.h, decoration: block),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
