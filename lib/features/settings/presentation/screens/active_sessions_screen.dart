import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/widgets/custom_app_bar_widget.dart';
import '../widgets/sessions_bloc_builder.dart';

class ActiveSessionsScreen extends StatelessWidget {
  const ActiveSessionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: CustomAppBarWidget(
        title: 'settings.sessions.title'.tr(context: context),
      ),
      body: const SafeArea(child: SessionsBlocBuilder()),
    );
  }
}
