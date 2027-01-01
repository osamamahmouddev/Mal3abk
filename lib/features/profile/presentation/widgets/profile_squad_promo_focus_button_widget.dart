import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/widgets/focus_glow_border_widget.dart';
import '../../../squad_promo/presentation/widgets/squad_promo_coupon_banner_widget.dart';

class ProfileSquadPromoFocusButtonWidget extends StatelessWidget {
  const ProfileSquadPromoFocusButtonWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'squad_promo.profile_entry'.tr(context: context),
      child: FocusGlowBorderWidget(
        borderRadius: 23,
        child: SquadPromoCouponBannerWidget(
          title: 'squad_promo.profile_entry'.tr(context: context),
          details: 'squad_promo.profile_entry_details'.tr(context: context),
          discountPercent: 15,
          compact: true,
          showNotches: false,
          onTap: () => Navigator.of(context).pushNamed(AppRoutes.squadPromo),
        ),
      ),
    );
  }
}
