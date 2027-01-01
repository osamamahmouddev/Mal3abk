import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_icons.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/icon_note_widget.dart';

/// Heads the join screen opened from a squad link, in place of the code field.
class SquadPromoJoinIntroWidget extends StatelessWidget {
  const SquadPromoJoinIntroWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'squad_promo.join_title'.tr(context: context),
          style: AppTextStyles.font15Bold,
        ),
        hSpace(10),
        IconNoteWidget(
          icon: AppIcons.groupsOutlined,
          iconColor: AppColors.goldDark,
          text: 'squad_promo.join_note'.tr(context: context),
        ),
      ],
    );
  }
}
