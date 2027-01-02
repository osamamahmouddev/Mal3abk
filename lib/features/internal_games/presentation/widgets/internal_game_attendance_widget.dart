import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import '../../../../core/app/app_spaces.dart';

import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../../data/models/internal_game_model.dart';
import '../cubit/internal_game_details_cubit.dart';
import 'internal_game_attendance_status_widget.dart';

class InternalGameAttendanceWidget extends StatelessWidget {
  const InternalGameAttendanceWidget({
    required this.game,
    required this.busy,
    super.key,
  });
  final InternalGameModel game;
  final bool busy;
  @override
  Widget build(BuildContext context) => CustomCardWidget(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'internal_games.attendance'.tr(context: context),
          style: AppTextStyles.font15Bold,
        ),
        hSpace(12),
        for (final status in [1, 2, 3, 0]) ...[
          InternalGameAttendanceStatusWidget(
            status: status,
            players: game.participants
                .where((player) => (player.attendance ?? 0) == status)
                .toList(growable: false),
          ),
          hSpace(7),
        ],
        if (game.canRespond) ...[
          hSpace(10),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: [
              for (final status in [1, 2, 3])
                CustomButton(
                  width: 96.w,
                  enabled: !busy,
                  type:
                      game.participants.any(
                        (p) => p.isMe && p.attendance == status,
                      )
                      ? CustomButtonType.secondary
                      : CustomButtonType.outline,
                  text: 'internal_games.attendance_$status'.tr(
                    context: context,
                  ),
                  onTap: () =>
                      context.read<InternalGameDetailsCubit>().respond(status),
                ),
            ],
          ),
        ],
      ],
    ),
  );
}
