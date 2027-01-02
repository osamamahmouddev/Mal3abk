import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/app/app_spaces.dart';

import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/custom_button.dart';

import '../../../../core/routes/routes.dart';
import '../../data/models/internal_game_model.dart';
import '../../data/models/internal_game_form_route_model.dart';
import '../cubit/internal_game_details_cubit.dart';
import 'internal_game_cancel_dialog_widget.dart';

class InternalGameManagementWidget extends StatelessWidget {
  const InternalGameManagementWidget({
    required this.game,
    required this.busy,
    super.key,
  });
  final InternalGameModel game;
  final bool busy;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      CustomButton(
        text: 'internal_games.finalize'.tr(context: context),
        enabled: !busy,
        isLoading: busy,
        onTap: () => context.read<InternalGameDetailsCubit>().finalize(),
      ),
      hSpace(8),
      Text(
        'internal_games.finalize_hint'.tr(context: context),
        style: AppTextStyles.font12Regular,
      ),
      hSpace(12),
      CustomButton(
        type: CustomButtonType.outline,
        text: 'internal_games.edit'.tr(context: context),
        enabled: !busy,
        onTap: () async {
          await Navigator.of(context).pushNamed(
            AppRoutes.internalGameForm,
            arguments: InternalGameFormRouteModel(
              teamId: game.teamId,
              game: game,
            ),
          );
          if (context.mounted) {
            context.read<InternalGameDetailsCubit>().load(game.id);
          }
        },
      ),
      hSpace(8),
      CustomButton(
        type: CustomButtonType.ghost,
        text: 'internal_games.cancel'.tr(context: context),
        enabled: !busy,
        onTap: () async {
          final reason = await showDialog<String>(
            context: context,
            builder: (_) => const InternalGameCancelDialogWidget(),
          );
          if (reason != null && context.mounted) {
            context.read<InternalGameDetailsCubit>().cancel(reason);
          }
        },
      ),
    ],
  );
}
