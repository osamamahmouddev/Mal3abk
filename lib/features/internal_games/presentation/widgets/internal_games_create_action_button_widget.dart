import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/widgets/custom_button.dart';
import '../cubit/internal_games_cubit.dart';
import 'internal_game_create_dialog_widget.dart';

class InternalGamesCreateActionButtonWidget extends StatelessWidget {
  const InternalGamesCreateActionButtonWidget({
    required this.teamId,
    this.centered = false,
    super.key,
  });

  final String teamId;
  final bool centered;

  @override
  Widget build(BuildContext context) => CustomButton(
    text: 'internal_games.create'.tr(context: context),
    icon: Icon(Icons.add_rounded, size: 18.r),
    width: centered ? 206.w : null,
    height: 50.h,
    onTap: () async {
      await InternalGameCreateDialogWidget.show(context, teamId: teamId);
      if (context.mounted) {
        context.read<InternalGamesCubit>().load(teamId);
      }
    },
  );
}
