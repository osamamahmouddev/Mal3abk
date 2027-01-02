import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/app_top_snack_bar.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../../../teams/data/models/formation_model.dart';
import '../../../teams/presentation/widgets/tactical_pitch_painter.dart';
import '../../data/models/internal_game_model.dart';
import '../../data/models/internal_game_participant_model.dart';
import '../cubit/internal_game_details_cubit.dart';
import 'internal_game_pitch_slot_widget.dart';
import 'internal_game_attendance_player_grid_widget.dart';
import 'internal_game_invite_players_sheet_widget.dart';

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

  Future<void> tapPlayer(
    InternalGameParticipantModel? player,
    int side,
    int index,
  ) async {
    if (!widget.game.canManage || widget.busy) return;
    if (selectedPlayerId == null) {
      if (player != null) setState(() => selectedPlayerId = player.playerId);
      if (player == null) await invitePlayers();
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

  Future<void> invitePlayers() async {
    if (!widget.game.canManage || widget.busy) return;
    final players = widget.game.participants
        .where((player) => !player.isMe)
        .toList(growable: false);
    final invitedCount = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.62),
      builder: (_) => InternalGameInvitePlayersSheetWidget(
        game: widget.game,
        players: players,
        onInvite: (playerIds) =>
            context.read<InternalGameDetailsCubit>().invitePlayers(playerIds),
      ),
    );
    if (!mounted || invitedCount == null) return;
    if (invitedCount == 0) {
      AppTopSnackBar.showInfo(
        context,
        'internal_games.no_new_invites'.tr(context: context),
      );
      return;
    }
    AppTopSnackBar.showSuccess(
      context,
      'internal_games.invite_sent'.tr(
        context: context,
        args: [
          NumberFormat.decimalPattern(
            context.locale.languageCode,
          ).format(invitedCount),
        ],
      ),
    );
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
          if (widget.game.canManage) ...[
            CustomButton(
              text: 'internal_games.invite_players'.tr(context: context),
              type: CustomButtonType.outline,
              height: 44.h,
              borderRadius: 12,
              borderColor: colorScheme.primary,
              foregroundColor: colorScheme.primary,
              icon: Icon(Icons.person_add_alt_1_rounded, size: 18.r),
              enabled: !widget.busy,
              onTap: invitePlayers,
            ),
            hSpace(12),
          ],
          AspectRatio(
            aspectRatio: 0.72,
            child: LayoutBuilder(
              builder: (context, constraints) => Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16.r),
                      child: CustomPaint(
                        painter: TacticalPitchPainter(
                          isDark:
                              Theme.of(context).brightness == Brightness.dark,
                        ),
                        child: const DecoratedBox(decoration: BoxDecoration()),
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
            InternalGameAttendancePlayerGridWidget(
              players: unplaced,
              selectedPlayerId: selectedPlayerId,
              onPlayerTap: widget.game.canManage && !widget.busy
                  ? (player) => setState(
                      () =>
                          selectedPlayerId = selectedPlayerId == player.playerId
                          ? null
                          : player.playerId,
                    )
                  : null,
            ),
          ],
        ],
      ),
    );
  }
}
