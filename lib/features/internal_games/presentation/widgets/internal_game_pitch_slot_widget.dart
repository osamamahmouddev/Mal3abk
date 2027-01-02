import 'package:flutter/material.dart';

import '../../../teams/presentation/widgets/tactical_player_disc_widget.dart';
import '../../data/models/internal_game_participant_model.dart';

class InternalGamePitchSlotWidget extends StatelessWidget {
  const InternalGamePitchSlotWidget({
    required this.slot,
    required this.positionIndex,
    required this.player,
    required this.selectedPlayerId,
    required this.canManage,
    required this.onTap,
    required this.onSwap,
    super.key,
  });

  final int slot;
  final int positionIndex;
  final InternalGameParticipantModel? player;
  final String? selectedPlayerId;
  final bool canManage;
  final VoidCallback onTap;
  final void Function(int from, int to) onSwap;

  @override
  Widget build(BuildContext context) {
    final participant = player;
    final isSelected = participant?.playerId == selectedPlayerId;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 340),
      switchInCurve: Curves.easeOutBack,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(scale: animation, child: child),
      ),
      child: Visibility(
        key: ValueKey(participant?.playerId ?? 'empty-$slot'),
        visible: participant != null || canManage,
        maintainState: false,
        child: IgnorePointer(
          ignoring: !canManage,
          child: TacticalPlayerDiscWidget(
            slot: slot,
            label: participant?.playerName.isNotEmpty == true
                ? participant!.playerName.characters.first.toUpperCase()
                : '+',
            name: participant?.playerName ?? '',
            avatarUrl: participant?.avatarUrl,
            isSelected: isSelected,
            isGoalkeeper: positionIndex == 0,
            isEmptySlot: participant == null,
            onTap: onTap,
            onSwap: onSwap,
          ),
        ),
      ),
    );
  }
}
