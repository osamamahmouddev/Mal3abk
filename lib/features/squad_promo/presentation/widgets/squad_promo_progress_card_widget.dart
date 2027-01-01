import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/extensions/app_display_extensions.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../../data/models/squad_promo_status_model.dart';
import 'squad_promo_progress_column_widget.dart';

class SquadPromoProgressCardWidget extends StatelessWidget {
  const SquadPromoProgressCardWidget({required this.status, super.key});

  final SquadPromoStatusModel status;

  @override
  Widget build(BuildContext context) {
    final statusKey = switch (status.status) {
      'in_progress' => 'squad_promo.status_in_progress',
      'issuing' => 'squad_promo.status_issuing',
      'available' => 'squad_promo.status_available',
      'consumed' => 'squad_promo.status_consumed',
      'feature_disabled' => 'squad_promo.status_disabled',
      _ => 'squad_promo.status_unavailable',
    };
    return CustomCardWidget(
      child: Column(
        children: [
          Text(
            'squad_promo.progress'.tr(context: context),
            textAlign: TextAlign.center,
            style: AppTextStyles.font16Bold,
          ),
          hSpace(12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: SquadPromoProgressColumnWidget(
                  label: 'squad_promo.members'.tr(context: context),
                  current: status.activeTeamMembers,
                  total: status.requiredTeamMembers,
                ),
              ),
              Expanded(
                child: SquadPromoProgressColumnWidget(
                  label: 'squad_promo.external_members'.tr(context: context),
                  current: status.attributedActiveMembers,
                  total: status.requiredAttributedMembers,
                ),
              ),
            ],
          ),
          hSpace(12),
          Text(
            statusKey.tr(context: context),
            textAlign: TextAlign.center,
            style: AppTextStyles.font14Medium.copyWith(
              color: status.canRedeem
                  ? AppColors.successGreen
                  : AppColors.textSecondary,
            ),
          ),
          if (status.canRedeem) ...[
            hSpace(8),
            Text(
              'squad_promo.reward_ready'.tr(
                context: context,
                namedArgs: {
                  'percent': status.discountPercent.toLocalizedDigits(
                    context.locale.languageCode,
                  ),
                },
              ),
              textAlign: TextAlign.center,
              style: AppTextStyles.font14Bold,
            ),
          ],
        ],
      ),
    );
  }
}
