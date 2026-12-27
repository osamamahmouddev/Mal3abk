import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/app/app_spaces.dart';

import '../../../../core/styles/app_text_styles.dart';

import '../../../../core/widgets/custom_card_widget.dart';
import '../../data/models/internal_game_model.dart';
import 'internal_game_player_widget.dart';

class InternalGameRosterWidget extends StatelessWidget {
  const InternalGameRosterWidget({
    required this.game,
    required this.busy,
    super.key,
  });
  final InternalGameModel game;
  final bool busy;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final side in [1, 2, 3, 0]) ...[
        Text(
          'internal_games.side_$side'.tr(context: context),
          style: AppTextStyles.font15Bold,
        ),
        hSpace(8),
        CustomCardWidget(
          child: Column(
            children: [
              for (final player in game.participants)
                if ((player.side ?? 0) == side)
                  InternalGamePlayerWidget(
                    game: game,
                    player: player,
                    busy: busy,
                  ),
              if (!game.participants.any((p) => (p.side ?? 0) == side))
                Text(
                  'internal_games.no_players'.tr(context: context),
                  style: AppTextStyles.font12Regular,
                ),
            ],
          ),
        ),
        hSpace(12),
      ],
    ],
  );
}
