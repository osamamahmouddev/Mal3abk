import 'package:flutter/widgets.dart';

import 'split_flap_text_widget.dart';

/// A changing number or time presented on the existing split-flap board.
/// The underlying widget handles Reduce Motion and only flips on value change.
class ScoreboardFlip extends StatelessWidget {
  const ScoreboardFlip({
    required this.value,
    required this.style,
    required this.tileColor,
    super.key,
  });

  final String value;
  final TextStyle style;
  final Color tileColor;

  @override
  Widget build(BuildContext context) =>
      SplitFlapTextWidget(text: value, style: style, tileColor: tileColor);
}
