import 'package:flutter/material.dart';

/// Rebuilds every open screen when [mode] changes. `AppColors` and
/// `AppTextStyles` read the theme without a [BuildContext], so a const widget
/// on a page left open would otherwise keep the old theme's colours.
class ThemeRefreshWidget extends StatefulWidget {
  const ThemeRefreshWidget({
    required this.mode,
    required this.child,
    super.key,
  });

  final ThemeMode mode;
  final Widget child;

  @override
  State<ThemeRefreshWidget> createState() => _ThemeRefreshWidgetState();
}

class _ThemeRefreshWidgetState extends State<ThemeRefreshWidget> {
  @override
  void didUpdateWidget(ThemeRefreshWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mode == widget.mode) return;
    void rebuild(Element element) {
      element.markNeedsBuild();
      element.visitChildren(rebuild);
    }

    // `visitChildElements` is not allowed while the tree is being built.
    (context as Element).visitChildren(rebuild);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
