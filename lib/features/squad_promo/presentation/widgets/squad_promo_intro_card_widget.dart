import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_icons.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/custom_card_widget.dart';

class SquadPromoIntroCardWidget extends StatelessWidget {
  const SquadPromoIntroCardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomCardWidget(
      child: Column(
        children: [
          Icon(AppIcons.groupsOutlined, size: 34, color: AppColors.redText),
          hSpace(10),
          Text(
            'squad_promo.intro_title'.tr(context: context),
            textAlign: TextAlign.center,
            style: AppTextStyles.font16Bold,
          ),
          hSpace(6),
          Text(
            'squad_promo.intro_body'.tr(context: context),
            textAlign: TextAlign.center,
            style: AppTextStyles.font14Regular,
          ),
        ],
      ),
    );
  }
}
