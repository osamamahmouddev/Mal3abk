import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../data/models/internal_game_page_model.dart';
import '../cubit/internal_games_cubit.dart';

class InternalGamesPaginationWidget extends StatelessWidget {
  const InternalGamesPaginationWidget({
    required this.teamId,
    required this.data,
    super.key,
  });
  final String teamId;
  final InternalGamePageModel data;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      if (data.page > 1)
        CustomButton(
          type: CustomButtonType.ghost,
          text: 'internal_games.previous'.tr(context: context),
          onTap: () => context.read<InternalGamesCubit>().load(
            teamId,
            page: data.page - 1,
          ),
        ),
      if (data.page * data.pageSize < data.totalCount)
        CustomButton(
          type: CustomButtonType.ghost,
          text: 'internal_games.next'.tr(context: context),
          onTap: () => context.read<InternalGamesCubit>().load(
            teamId,
            page: data.page + 1,
          ),
        ),
    ],
  );
}
