import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/widgets/custom_state_widget.dart';
import '../../../../core/widgets/mal3abak_loading_widget.dart';
import '../cubit/internal_game_details_cubit.dart';
import '../cubit/internal_game_details_state.dart';
import 'internal_game_details_widget.dart';

class InternalGameDetailsBlocBuilder extends StatelessWidget {
  const InternalGameDetailsBlocBuilder({required this.id, super.key});
  final String id;
  @override
  Widget build(BuildContext context) =>
      BlocBuilder<InternalGameDetailsCubit, InternalGameDetailsState>(
        builder: (context, state) => switch (state) {
          InternalGameDetailsSuccess(
            :final game,
            :final busy,
            :final message,
          ) =>
            InternalGameDetailsWidget(game: game, busy: busy, message: message),
          InternalGameDetailsError(:final message) => CustomStateWidget(
            title: message.tr(context: context),
            description: '',
            actionText: 'common.retry'.tr(context: context),
            onActionTap: () =>
                context.read<InternalGameDetailsCubit>().load(id),
          ),
          _ => const Center(child: Mal3abakLoadingWidget()),
        },
      );
}
