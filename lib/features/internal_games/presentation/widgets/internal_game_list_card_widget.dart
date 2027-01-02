import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/widgets/fade_slide_in_widget.dart';
import '../../data/models/internal_game_model.dart';
import 'internal_game_list_card_body_widget.dart';
import 'internal_game_list_card_header_widget.dart';

class InternalGameListCardWidget extends StatelessWidget {
  const InternalGameListCardWidget({
    required this.game,
    required this.onTap,
    super.key,
  });

  final InternalGameModel game;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return FadeSlideInWidget(
      child: Material(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(22.r),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InternalGameListCardHeaderWidget(game: game),
              InternalGameListCardBodyWidget(game: game),
            ],
          ),
        ),
      ),
    );
  }
}
