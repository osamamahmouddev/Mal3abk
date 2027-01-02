import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/extensions/app_display_extensions.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/widgets/initials_avatar_widget.dart';
import '../../data/models/internal_game_participant_model.dart';

class InternalGameAttendeeAvatarWidget extends StatelessWidget {
  const InternalGameAttendeeAvatarWidget({
    required this.player,
    required this.size,
    super.key,
  });

  final InternalGameParticipantModel player;
  final double size;

  @override
  Widget build(BuildContext context) {
    final initials = player.playerName.trim().isEmpty
        ? '?'
        : player.playerName.initials;
    final fallback = InitialsAvatarWidget(
      initials: initials,
      color: AppColors.navyFill,
      size: 24,
    );

    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(2.r),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        shape: BoxShape.circle,
      ),
      child: ClipOval(
        child: switch (player.avatarUrl) {
          final String avatarUrl when avatarUrl.trim().isNotEmpty =>
            CachedNetworkImage(
              imageUrl: avatarUrl,
              fit: BoxFit.cover,
              placeholder: (_, _) => fallback,
              errorWidget: (_, _, _) => fallback,
            ),
          _ => fallback,
        },
      ),
    );
  }
}
