import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import '../../../../core/app/app_spaces.dart';

import '../../../../core/styles/app_text_styles.dart';

import '../../data/models/internal_game_model.dart';
import '../../data/models/internal_game_participant_model.dart';
import '../cubit/internal_game_details_cubit.dart';

class InternalGamePlayerWidget extends StatelessWidget {
  const InternalGamePlayerWidget({
    required this.game,
    required this.player,
    required this.busy,
    super.key,
  });
  final InternalGameModel game;
  final InternalGameParticipantModel player;
  final bool busy;
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(vertical: 6.h),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(player.playerName, style: AppTextStyles.font14SemiBold),
              hSpace(3),
              Text(
                'internal_games.attendance_${player.attendance ?? 0}'.tr(
                  context: context,
                ),
                style: AppTextStyles.font12Regular,
              ),
            ],
          ),
        ),
        if (game.canManage && player.attendance == 1)
          DropdownButton<int>(
            value: player.side ?? 0,
            underline: hSpace(0),
            items: [
              for (final side in [0, 1, 2, 3])
                DropdownMenuItem(
                  value: side,
                  child: Text(
                    'internal_games.side_$side'.tr(context: context),
                    style: AppTextStyles.font12Regular,
                  ),
                ),
            ],
            onChanged: busy
                ? null
                : (value) => context
                      .read<InternalGameDetailsCubit>()
                      .assignPlayer(player.playerId, value == 0 ? null : value),
          ),
      ],
    ),
  );
}
