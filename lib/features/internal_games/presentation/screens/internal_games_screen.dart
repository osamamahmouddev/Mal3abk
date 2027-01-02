import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/widgets/custom_app_bar_widget.dart';
import '../../data/models/internal_games_route_model.dart';
import '../widgets/internal_games_bloc_builder.dart';
import '../widgets/internal_games_bottom_action_bloc_builder.dart';

class InternalGamesScreen extends StatelessWidget {
  const InternalGamesScreen({required this.args, super.key});
  final InternalGamesRouteModel args;
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    appBar: CustomAppBarWidget(
      title: 'internal_games.title'.tr(context: context),
    ),
    body: SafeArea(child: InternalGamesBlocBuilder(args: args)),
    bottomNavigationBar: args.canCreate
        ? InternalGamesBottomActionBlocBuilder(teamId: args.teamId)
        : null,
  );
}
