import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/widgets/app_top_snack_bar.dart';
import '../../../../core/widgets/glow_border_card_widget.dart';

class VenueRecommendationHomeCard extends StatelessWidget {
  const VenueRecommendationHomeCard({super.key});

  static const String _recommendedVenueUrl =
      'https://mal3abk-venue.vercel.app/register?mode=recommend';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: GlowBorderCardWidget(
        icon: Icons.add_location_alt_rounded,
        title: 'home.recommend_venue_title'.tr(context: context),
        subtitle: 'home.recommend_venue_subtitle'.tr(context: context),
        onTap: () async {
          final opened = await launchUrl(
            Uri.parse(_recommendedVenueUrl),
            mode: LaunchMode.externalApplication,
          );
          if (!opened && context.mounted) {
            AppTopSnackBar.showError(
              context,
              'common.link_open_failed'.tr(context: context),
            );
          }
        },
      ),
    );
  }
}
