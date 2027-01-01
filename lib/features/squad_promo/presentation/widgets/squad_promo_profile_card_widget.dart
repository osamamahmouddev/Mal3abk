import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/routes/routes.dart';
import '../../../../core/styles/app_icons.dart';
import '../../../../core/widgets/glow_border_card_widget.dart';

/// The last item of Profile: opens the squad promo code screen.
class SquadPromoProfileCardWidget extends StatelessWidget {
  const SquadPromoProfileCardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return GlowBorderCardWidget(
      icon: AppIcons.groupsOutlined,
      title: 'squad_promo.profile_entry'.tr(context: context),
      subtitle: 'squad_promo.profile_subtitle'.tr(context: context),
      onTap: () => Navigator.of(context).pushNamed(AppRoutes.squadPromo),
    );
  }
}
