import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import '../../../../core/app/app_spaces.dart';

import '../../../../core/styles/app_text_styles.dart';
import 'internal_game_list_card_widget.dart';
import 'internal_games_pagination_widget.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/widgets/custom_state_widget.dart';
import '../../../../core/widgets/mal3abak_loading_widget.dart';
import '../../data/models/internal_games_route_model.dart';
import '../cubit/internal_games_cubit.dart';
import '../cubit/internal_games_state.dart';

class InternalGamesBlocBuilder extends StatelessWidget {
  const InternalGamesBlocBuilder({required this.args, super.key});
  final InternalGamesRouteModel args;
  @override
  Widget build(BuildContext context) =>
      BlocBuilder<InternalGamesCubit, InternalGamesState>(
        builder: (context, state) => switch (state) {
          InternalGamesSuccess(:final data) => RefreshIndicator(
            onRefresh: () => context.read<InternalGamesCubit>().load(
              args.teamId,
              page: data.page,
            ),
            child: ListView(
              padding: EdgeInsets.all(16.w),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                if (data.items.isEmpty)
                  Text(
                    'internal_games.empty'.tr(context: context),
                    style: AppTextStyles.font14Regular,
                  ),
                for (final game in data.items) ...[
                  InternalGameListCardWidget(
                    onTap: () async {
                      await Navigator.of(context).pushNamed(
                        AppRoutes.internalGameDetails,
                        arguments: game.id,
                      );
                      if (context.mounted) {
                        context.read<InternalGamesCubit>().load(
                          args.teamId,
                          page: data.page,
                        );
                      }
                    },
                    game: game,
                  ),
                  hSpace(12),
                ],
                InternalGamesPaginationWidget(teamId: args.teamId, data: data),
              ],
            ),
          ),
          InternalGamesError(:final message) => CustomStateWidget(
            title: message.tr(context: context),
            description: '',
            actionText: 'common.retry'.tr(context: context),
            onActionTap: () =>
                context.read<InternalGamesCubit>().load(args.teamId),
          ),
          _ => const Center(child: Mal3abakLoadingWidget()),
        },
      );
}
