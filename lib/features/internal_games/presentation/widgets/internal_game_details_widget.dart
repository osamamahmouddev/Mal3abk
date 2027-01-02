import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';

import 'internal_game_info_widget.dart';
import '../../data/models/internal_game_model.dart';
import '../cubit/internal_game_details_cubit.dart';
import 'internal_game_attendance_widget.dart';
import 'internal_game_management_widget.dart';
import 'internal_game_roster_widget.dart';
import 'internal_game_lineup_widget.dart';

class InternalGameDetailsWidget extends StatelessWidget {
  const InternalGameDetailsWidget({
    required this.game,
    required this.busy,
    this.message,
    super.key,
  });
  final InternalGameModel game;
  final bool busy;
  final String? message;
  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: () => context.read<InternalGameDetailsCubit>().load(game.id),
    child: ListView(
      padding: EdgeInsets.all(16.w),
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        InternalGameInfoWidget(game: game),
        hSpace(12),
        if (message != null) ...[
          Text(
            message!.tr(context: context),
            style: AppTextStyles.font14Regular.copyWith(
              color: AppColors.redAccentText,
            ),
          ),
          hSpace(12),
        ],
        InternalGameAttendanceWidget(game: game, busy: busy),
        hSpace(12),
        InternalGameLineupWidget(game: game, busy: busy),
        hSpace(12),
        InternalGameRosterWidget(game: game, busy: busy),
        hSpace(12),
        if (game.canManage)
          InternalGameManagementWidget(game: game, busy: busy),
      ],
    ),
  );
}
