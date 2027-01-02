import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/styles/app_text_styles.dart';
import '../../data/models/internal_game_participant_model.dart';
import 'internal_game_attendee_avatar_widget.dart';

/// Compact player cards used in each attendance group. A fixed grid keeps
/// names aligned and prevents long names from creating an unpredictable Wrap.
class InternalGameAttendancePlayerGridWidget extends StatelessWidget {
  const InternalGameAttendancePlayerGridWidget({
    required this.players,
    this.selectedPlayerId,
    this.onPlayerTap,
    super.key,
  });

  final List<InternalGameParticipantModel> players;
  final String? selectedPlayerId;
  final ValueChanged<InternalGameParticipantModel>? onPlayerTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: players.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisExtent: 48.h,
        crossAxisSpacing: 8.w,
        mainAxisSpacing: 8.h,
      ),
      itemBuilder: (context, index) {
        final player = players[index];
        final isSelected = player.playerId == selectedPlayerId;
        return GestureDetector(
          onTap: onPlayerTap == null ? null : () => onPlayerTap!(player),
          child: Container(
            padding: EdgeInsetsDirectional.only(start: 6.w, end: 10.w),
            decoration: BoxDecoration(
              color: isSelected ? colors.primaryContainer : colors.surface,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(
                color: isSelected ? colors.primary : colors.outlineVariant,
              ),
            ),
            child: Row(
              children: [
                InternalGameAttendeeAvatarWidget(player: player, size: 34.r),
                SizedBox(width: 7.w),
                Expanded(
                  child: Text(
                    player.playerName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.font11Bold.copyWith(
                      color: isSelected
                          ? colors.onPrimaryContainer
                          : colors.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
