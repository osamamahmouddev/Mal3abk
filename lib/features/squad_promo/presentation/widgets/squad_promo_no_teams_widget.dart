import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_icons.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_card_widget.dart';

class SquadPromoNoTeamsWidget extends StatelessWidget {
  const SquadPromoNoTeamsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomCardWidget(
      child: Column(
        children: [
          const Icon(
            AppIcons.groupsOutlined,
            size: 34,
            color: AppColors.brandRed,
          ),
          hSpace(10),
          Text(
            'squad_promo.no_teams_title'.tr(context: context),
            textAlign: TextAlign.center,
            style: AppTextStyles.font16Bold,
          ),
          hSpace(6),
          Text(
            'squad_promo.no_teams_body'.tr(context: context),
            textAlign: TextAlign.center,
            style: AppTextStyles.font14Regular,
          ),
          hSpace(14),
          CustomButton(
            text: 'home.create_team'.tr(context: context),
            icon: const Icon(AppIcons.addCircleOutline),
            width: double.infinity,
            height: 46.h,
            borderRadius: 12,
            backgroundColor: AppColors.brandRed,
            textStyle: AppTextStyles.font14Bold,
            onTap: () => Navigator.of(context).pushNamed(AppRoutes.createTeam),
          ),
        ],
      ),
    );
  }
}
