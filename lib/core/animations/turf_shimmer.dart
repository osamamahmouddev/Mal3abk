import 'package:flutter/widgets.dart';

import 'turf_shimmer_widget.dart';

/// Reuses the pitch-stripe shimmer already used by app skeletons.
class TurfShimmer extends StatelessWidget {
  const TurfShimmer({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      RepaintBoundary(child: TurfShimmerWidget(child: child));
}
