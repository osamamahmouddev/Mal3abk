import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_icons.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../../../../core/widgets/page_title_header_widget.dart';
import '../widgets/squad_promo_content_bloc_builder.dart';

class SquadPromoScreen extends StatelessWidget {
  const SquadPromoScreen({required this.shareBaseUrl, super.key});

  final String shareBaseUrl;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          PageTitleHeaderWidget(
            title: 'squad_promo.title'.tr(context: context),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsetsDirectional.fromSTEB(16.w, 16.h, 16.w, 24.h),
              child: Column(
                children: [
                  CustomCardWidget(
                    child: Column(
                      children: [
                        const Icon(
                          AppIcons.groupsOutlined,
                          size: 34,
                          color: AppColors.brandRed,
                        ),
                        hSpace(10),
                        Text(
                          'squad_promo.intro_title'.tr(context: context),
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
                  ),
                  hSpace(12),
                  SquadPromoContentBlocBuilder(shareBaseUrl: shareBaseUrl),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
