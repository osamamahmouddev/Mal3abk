import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_text_styles.dart';

import '../../../../core/widgets/custom_card_widget.dart';
import '../../../../core/routes/routes.dart';
import '../../data/models/internal_games_route_model.dart';

class TeamInternalGamesEntryWidget extends StatelessWidget {
  const TeamInternalGamesEntryWidget({
    required this.teamId,
    required this.canCreate,
    super.key,
  });
  final String teamId;
  final bool canCreate;
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return CustomCardWidget(
      onTap: () => Navigator.of(context).pushNamed(
        AppRoutes.internalGames,
        arguments: InternalGamesRouteModel(
          teamId: teamId,
          canCreate: canCreate,
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.groups_outlined, color: colorScheme.primary, size: 26.r),
          vSpace(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'internal_games.title'.tr(context: context),
                  style: AppTextStyles.font15Bold,
                ),
                hSpace(4),
                Text(
                  'internal_games.subtitle'.tr(context: context),
                  style: AppTextStyles.font12Regular,
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, textDirection: Directionality.of(context)),
        ],
      ),
    );
  }
}
