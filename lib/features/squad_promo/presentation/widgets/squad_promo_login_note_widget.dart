import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/local_storage/pending_squad_promo_attribution.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_icons.dart';
import '../../../../core/widgets/icon_note_widget.dart';

/// Tells a player who opened a squad link that signing in leads to the team.
class SquadPromoLoginNoteWidget extends StatelessWidget {
  const SquadPromoLoginNoteWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String?>(
      valueListenable: PendingSquadPromoAttribution.listenable,
      builder: (context, code, note) =>
          code == null ? const SizedBox.shrink() : note!,
      child: Padding(
        padding: EdgeInsets.only(bottom: 16.h),
        child: IconNoteWidget(
          icon: AppIcons.groupsOutlined,
          iconColor: AppColors.goldDark,
          text: 'squad_promo.login_note'.tr(context: context),
        ),
      ),
    );
  }
}
