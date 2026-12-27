import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/widgets/custom_app_bar_widget.dart';
import '../../data/models/internal_game_form_route_model.dart';
import '../widgets/internal_game_form_widget.dart';
import '../widgets/internal_game_form_bloc_listener.dart';

class InternalGameFormScreen extends StatelessWidget {
  const InternalGameFormScreen({required this.args, super.key});
  final InternalGameFormRouteModel args;
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.pageBackground,
    appBar: CustomAppBarWidget(
      title: 'internal_games.form'.tr(context: context),
    ),
    body: SafeArea(
      child: InternalGameFormBlocListener(
        child: InternalGameFormWidget(args: args),
      ),
    ),
  );
}
