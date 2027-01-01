import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/widgets/custom_app_bar_widget.dart';
import '../widgets/squad_promo_content_bloc_builder.dart';

class SquadPromoScreen extends StatelessWidget {
  const SquadPromoScreen({required this.shareBaseUrl, super.key});

  final String shareBaseUrl;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: CustomAppBarWidget(
        title: 'squad_promo.title'.tr(context: context),
      ),
      body: SquadPromoContentBlocBuilder(shareBaseUrl: shareBaseUrl),
    );
  }
}
