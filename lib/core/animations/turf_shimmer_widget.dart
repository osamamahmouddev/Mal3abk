import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import 'app_animations.dart';

/// The loading shimmer, drawn like a freshly mown pitch: instead of one
/// shine, a wide and a narrow light band (the mower stripes) pass across at
/// a slight slant, slower than a usual shimmer, so loading feels calm.
///
/// Same cost as a plain shimmer (one gradient); it stays still with reduced
/// motion.
class TurfShimmerWidget extends StatelessWidget {
  const TurfShimmerWidget({required this.child, super.key});

  final Widget child;

  static final Duration period = AppAnimations.hero * 3;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final gradient = LinearGradient(
      // A slight slant, as stripes look from the stands.
      begin: const Alignment(-1, -0.35),
      end: const Alignment(1, 0.35),
      colors: [
        colorScheme.surfaceContainerHighest,
        colorScheme.surfaceContainerHighest,
        colorScheme.surface,
        colorScheme.surfaceContainerHighest,
        colorScheme.surface,
        colorScheme.surfaceContainerHighest,
        colorScheme.surfaceContainerHighest,
      ],
      stops: const [0, 0.32, 0.42, 0.52, 0.6, 0.66, 1],
    );
    return Shimmer(
      gradient: gradient,
      period: period,
      direction: Directionality.of(context) == TextDirection.rtl
          ? ShimmerDirection.rtl
          : ShimmerDirection.ltr,
      enabled: !AppAnimations.isReduced(context),
      child: child,
    );
  }
}
