import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/widgets/custom_button.dart';
import '../cubit/internal_game_form_cubit.dart';
import '../cubit/internal_game_form_state.dart';

class InternalGameFormSubmitBlocBuilder extends StatelessWidget {
  const InternalGameFormSubmitBlocBuilder({required this.onSubmit, super.key});
  final VoidCallback onSubmit;
  @override
  Widget build(BuildContext context) =>
      BlocBuilder<InternalGameFormCubit, InternalGameFormState>(
        builder: (context, state) => CustomButton(
          text: 'internal_games.save'.tr(context: context),
          isLoading: state is InternalGameFormLoading,
          onTap: onSubmit,
        ),
      );
}
