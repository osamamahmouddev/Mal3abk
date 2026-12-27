import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/widgets/app_top_snack_bar.dart';
import '../cubit/internal_game_form_cubit.dart';
import '../cubit/internal_game_form_state.dart';

class InternalGameFormBlocListener extends StatelessWidget {
  const InternalGameFormBlocListener({required this.child, super.key});
  final Widget child;
  @override
  Widget build(BuildContext context) =>
      BlocListener<InternalGameFormCubit, InternalGameFormState>(
        listener: (context, state) {
          switch (state) {
            case InternalGameFormSuccess(:final game):
              Navigator.of(context).pop(game.id);
            case InternalGameFormError(:final message):
              AppTopSnackBar.showError(context, message.tr(context: context));
            default:
              break;
          }
        },
        child: child,
      );
}
