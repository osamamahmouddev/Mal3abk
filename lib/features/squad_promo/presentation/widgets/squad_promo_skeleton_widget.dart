import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/animations/turf_shimmer_widget.dart';

/// Stands in for the squad's progress while it loads.
class SquadPromoSkeletonWidget extends StatelessWidget {
  const SquadPromoSkeletonWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return TurfShimmerWidget(
      child: Container(
        height: 160.h,
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: colorScheme.outlineVariant),
        ),
      ),
    );
  }
}
