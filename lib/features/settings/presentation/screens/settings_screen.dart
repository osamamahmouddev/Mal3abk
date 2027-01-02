import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_icons.dart';
import '../../../../core/theme/app_theme_preference.dart';
import '../../../../core/widgets/custom_app_bar_widget.dart';
import '../../../main_shell/presentation/widgets/whats_new_dialog.dart';
import '../widgets/account_action_bloc_listener.dart';
import '../widgets/consents_bloc_builder.dart';
import '../widgets/notification_preferences_bloc_builder.dart';
import '../widgets/settings_account_section_widget.dart';
import '../widgets/settings_action_tile_widget.dart';
import '../widgets/settings_language_section_widget.dart';
import '../widgets/settings_section_card_widget.dart';
import '../widgets/settings_switch_tile_widget.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AccountActionBlocListener(
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: CustomAppBarWidget(
          title: 'settings.title'.tr(context: context),
        ),
        body: SafeArea(
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            children: [
              const SettingsLanguageSectionWidget(),
              hSpace(20),
              ValueListenableBuilder<ThemeMode>(
                valueListenable: AppThemePreference.mode,
                builder: (context, mode, _) => SettingsSwitchTileWidget(
                  title: 'settings.dark_mode'.tr(context: context),
                  subtitle: 'settings.dark_mode_description'.tr(
                    context: context,
                  ),
                  value: mode == ThemeMode.dark,
                  onChanged: AppThemePreference.setDark,
                ),
              ),
              hSpace(20),
              SettingsSectionCardWidget(
                title: 'settings.general_section'.tr(context: context),
                children: [
                  SettingsActionTileWidget(
                    icon: AppIcons.autoAwesomeRounded,
                    title: 'settings.whats_new'.tr(context: context),
                    onTap: () => WhatsNewDialog.show(context),
                  ),
                ],
              ),
              hSpace(20),
              const NotificationPreferencesBlocBuilder(),
              hSpace(20),
              const ConsentsBlocBuilder(),
              hSpace(20),
              const SettingsAccountSectionWidget(),
            ],
          ),
        ),
      ),
    );
  }
}
