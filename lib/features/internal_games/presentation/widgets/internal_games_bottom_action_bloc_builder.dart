import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/bottom_action_bar_widget.dart';
import '../cubit/internal_games_cubit.dart';
import '../cubit/internal_games_state.dart';
import 'internal_games_create_action_button_widget.dart';

class InternalGamesBottomActionBlocBuilder extends StatelessWidget {
  const InternalGamesBottomActionBlocBuilder({required this.teamId, super.key});

  final String teamId;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<InternalGamesCubit, InternalGamesState>(
        builder: (context, state) => switch (state) {
          InternalGamesSuccess(:final data) when data.items.isEmpty =>
            const Offstage(),
          _ => BottomActionBarWidget(
            child: InternalGamesCreateActionButtonWidget(teamId: teamId),
          ),
        },
      );
}
