import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/widgets/bottom_action_bar_widget.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/widgets/custom_app_bar_widget.dart';
import '../cubit/internal_games_cubit.dart';
import '../../data/models/internal_games_route_model.dart';
import '../widgets/internal_games_bloc_builder.dart';
import '../widgets/internal_game_create_dialog_widget.dart';

class InternalGamesScreen extends StatelessWidget {
  const InternalGamesScreen({required this.args, super.key});
  final InternalGamesRouteModel args;
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.pageBackground,
    appBar: CustomAppBarWidget(
      title: 'internal_games.title'.tr(context: context),
    ),
    body: SafeArea(child: InternalGamesBlocBuilder(args: args)),
    bottomNavigationBar: args.canCreate
        ? BottomActionBarWidget(
            child: CustomButton(
              text: 'internal_games.create'.tr(context: context),
              icon: const Icon(Icons.add_rounded),
              onTap: () async {
                await InternalGameCreateDialogWidget.show(
                  context,
                  teamId: args.teamId,
                );
                if (context.mounted) {
                  context.read<InternalGamesCubit>().load(args.teamId);
                }
              },
            ),
          )
        : null,
  );
}
