import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/widgets/custom_app_bar_widget.dart';
import '../widgets/internal_game_details_bloc_builder.dart';

class InternalGameDetailsScreen extends StatelessWidget {
  const InternalGameDetailsScreen({required this.id, super.key});
  final String id;
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.pageBackground,
    appBar: CustomAppBarWidget(
      title: 'internal_games.details'.tr(context: context),
    ),
    body: SafeArea(child: InternalGameDetailsBlocBuilder(id: id)),
  );
}
