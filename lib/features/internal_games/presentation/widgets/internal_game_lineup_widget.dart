import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../../../teams/data/models/formation_model.dart';
import '../../../teams/presentation/widgets/tactical_pitch_painter.dart';
import '../../data/models/internal_game_model.dart';
import '../../data/models/internal_game_participant_model.dart';
import '../cubit/internal_game_details_cubit.dart';
import 'internal_game_pitch_slot_widget.dart';

class InternalGameLineupWidget extends StatefulWidget {
  const InternalGameLineupWidget({
    required this.game,
    required this.busy,
    super.key,
  });

  final InternalGameModel game;
  final bool busy;

  @override
  State<InternalGameLineupWidget> createState() =>
      InternalGameLineupWidgetState();
}

class InternalGameLineupWidgetState extends State<InternalGameLineupWidget> {
  String? selectedPlayerId;

  void movePlayer(InternalGameParticipantModel player, int side, int index) {
    if (widget.busy || !widget.game.canManage) return;
    context.read<InternalGameDetailsCubit>().assignPosition(
      player.playerId,
      side,
      index,
    );
    setState(() => selectedPlayerId = null);
  }

  void tapPlayer(InternalGameParticipantModel? player, int side, int index) {
    if (!widget.game.canManage || widget.busy) return;
    if (selectedPlayerId == null) {
      if (player != null) setState(() => selectedPlayerId = player.playerId);
      return;
    }
    if (player?.playerId == selectedPlayerId) {
      setState(() => selectedPlayerId = null);
      return;
    }
    final selected = widget.game.participants.where(
      (item) => item.playerId == selectedPlayerId,
    );
    if (selected.isNotEmpty) movePlayer(selected.first, side, index);
  }

  void dragPlayer(int fromSlot, int toSlot, int playersPerSide) {
    if (!widget.game.canManage || widget.busy) return;
    final sourceSide = fromSlot ~/ playersPerSide + 1;
    final sourceIndex = fromSlot % playersPerSide;
    final player = widget.game.participants.where(
      (item) => item.side == sourceSide && item.positionIndex == sourceIndex,
    );
    if (player.isEmpty) return;
    movePlayer(
      player.first,
      toSlot ~/ playersPerSide + 1,
      toSlot % playersPerSide,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final size = widget.game.playersPerSide;
    final positions = FormationModel.forSize(size).first.positions;
    final unplaced = widget.game.participants
        .where(
          (player) => player.attendance == 1 && player.positionIndex == null,
        )
        .toList(growable: false);

    return CustomCardWidget(
      padding: EdgeInsets.all(14.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'internal_games.lineup'.tr(context: context),
            style: AppTextStyles.font16Bold.copyWith(
              color: colorScheme.secondary,
            ),
          ),
          hSpace(4),
          Text(
            widget.game.canManage
                ? 'internal_games.lineup_edit_hint'.tr(context: context)
                : 'internal_games.lineup_view_hint'.tr(context: context),
            style: AppTextStyles.font11Regular,
          ),
          hSpace(12),
          AspectRatio(
            aspectRatio: 0.72,
            child: LayoutBuilder(
              builder: (context, constraints) => Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16.r),
                      child: const CustomPaint(
                        painter: TacticalPitchPainter(),
                        child: DecoratedBox(decoration: BoxDecoration()),
                      ),
                    ),
                  ),
                  for (final side in [1, 2])
                    for (var index = 0; index < positions.length; index++)
                      Builder(
                        builder: (context) {
                          final players = widget.game.participants
                              .where(
                                (item) =>
                                    item.side == side &&
                                    item.positionIndex == index &&
                                    item.attendance == 1,
                              )
                              .toList(growable: false);
                          final player = players.isEmpty ? null : players.first;
                          final point = positions[index];
                          final y = side == 1
                              ? 0.035 + point.dy * 0.44
                              : 0.525 + (1 - point.dy) * 0.44;
                          final slot = (side - 1) * size + index;
                          return Positioned(
                            left: constraints.maxWidth * point.dx - 39.w,
                            top: constraints.maxHeight * y - 30.h,
                            child: InternalGamePitchSlotWidget(
                              slot: slot,
                              positionIndex: index,
                              player: player,
                              selectedPlayerId: selectedPlayerId,
                              canManage: widget.game.canManage,
                              onTap: () => tapPlayer(player, side, index),
                              onSwap: (from, to) => dragPlayer(from, to, size),
                            ),
                          );
                        },
                      ),
                ],
              ),
            ),
          ),
          if (unplaced.isNotEmpty) ...[
            hSpace(10),
            Text(
              'internal_games.unplaced_players'.tr(context: context),
              style: AppTextStyles.font12SemiBold,
            ),
            hSpace(6),
            Wrap(
              spacing: 6.w,
              runSpacing: 6.h,
              children: [
                for (final player in unplaced)
                  GestureDetector(
                    onTap: widget.game.canManage && !widget.busy
                        ? () => setState(
                            () => selectedPlayerId =
                                selectedPlayerId == player.playerId
                                ? null
                                : player.playerId,
                          )
                        : null,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 7.h,
                      ),
                      decoration: BoxDecoration(
                        color: selectedPlayerId == player.playerId
                            ? colorScheme.primaryContainer
                            : colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(999.r),
                      ),
                      child: Text(
                        player.playerName,
                        style: AppTextStyles.font12SemiBold.copyWith(
                          color: selectedPlayerId == player.playerId
                              ? colorScheme.onPrimaryContainer
                              : colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
