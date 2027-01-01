import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/extensions/app_display_extensions.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../../../explore/presentation/cubit/pitch_booking_cubit.dart';
import '../../data/models/squad_promo_reward_model.dart';

/// Offers the team's one-time squad discount on the booking being reviewed.
class SquadPromoBookingCardWidget extends StatelessWidget {
  const SquadPromoBookingCardWidget({
    required this.reward,
    required this.isUsed,
    required this.enabled,
    super.key,
  });

  final SquadPromoRewardModel reward;
  final bool isUsed;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final cubit = context.read<PitchBookingCubit>();
    final title = 'squad_promo.booking_use'.tr(
      context: context,
      namedArgs: {
        'team': reward.teamName,
        'percent': reward.discountPercent.toLocalizedDigits(
          context.locale.languageCode,
        ),
      },
    );
    // One control for a screen reader: the card and its switch do the same.
    return MergeSemantics(
      child: CustomCardWidget(
        padding: EdgeInsets.all(16.r),
        onTap: enabled ? () => cubit.setSquadPromoUsed(!isUsed) : null,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.font14Bold),
                  hSpace(4),
                  Text(
                    'squad_promo.booking_use_note'.tr(context: context),
                    style: AppTextStyles.font12Regular.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            vSpace(12),
            Switch.adaptive(
              value: isUsed,
              onChanged: enabled ? cubit.setSquadPromoUsed : null,
              activeTrackColor: colorScheme.secondary,
              inactiveTrackColor: colorScheme.surfaceContainerHighest,
              inactiveThumbColor: colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
