import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../data/models/internal_game_participant_model.dart';
import 'internal_game_attendee_avatar_widget.dart';

class InternalGameAttendancePreviewWidget extends StatelessWidget {
  const InternalGameAttendancePreviewWidget({required this.players, super.key});

  final List<InternalGameParticipantModel> players;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    const maxVisiblePlayers = 5;
    final visiblePlayers = players.take(maxVisiblePlayers).toList();
    final avatarSize = 24.r;
    final overlap = 7.r;
    final step = avatarSize - overlap;
    final stackWidth = (visiblePlayers.length + 1) * step + overlap;

    return Container(
      width: stackWidth,
      height: avatarSize,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          PositionedDirectional(
            start: 0,
            child: Container(
              width: avatarSize,
              height: avatarSize,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colorScheme.surface,
                shape: BoxShape.circle,
                border: Border.all(
                  color: colorScheme.outlineVariant,
                  width: 1.2,
                ),
              ),
              child: Icon(
                Icons.add_rounded,
                size: 15.r,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          for (final (index, player) in visiblePlayers.indexed)
            PositionedDirectional(
              start: (index + 1) * step,
              child: InternalGameAttendeeAvatarWidget(
                player: player,
                size: avatarSize,
              ),
            ),
        ],
      ),
    );
  }
}
