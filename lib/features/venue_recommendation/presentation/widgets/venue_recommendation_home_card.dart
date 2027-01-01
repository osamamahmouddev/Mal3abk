import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/focus_glow_border_widget.dart';

const _recommendedVenueUrl =
    'https://mal3abk-venue.vercel.app/register?mode=recommend';

class VenueRecommendationHomeCard extends StatelessWidget {
  const VenueRecommendationHomeCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'home.recommend_venue_title'.tr(),
      child: GestureDetector(
        onTap: () async {
          final opened = await launchUrl(
            Uri.parse(_recommendedVenueUrl),
            mode: LaunchMode.externalApplication,
          );
          if (!opened && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('common.link_open_failed'.tr())),
            );
          }
        },
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: FocusGlowBorderWidget(
            borderRadius: 30,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.brandSurface,
                    AppColors.brandSurfaceRaised,
                  ],
                ),
                borderRadius: BorderRadius.circular(30.r),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.navyShadow30,
                    blurRadius: 18,
                    offset: Offset(0, 9),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 40.w,
                    height: 40.w,
                    decoration: BoxDecoration(
                      color: AppColors.accentGold,
                      borderRadius: BorderRadius.circular(13.r),
                    ),
                    child: Icon(
                      Icons.add_location_alt_rounded,
                      color: AppColors.brandSurface,
                      size: 22,
                    ),
                  ),
                  vSpace(14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'home.recommend_venue_title'.tr(),
                          style: AppTextStyles.font15Bold.copyWith(
                            color: AppColors.white,
                          ),
                        ),
                        hSpace(4),
                        Text(
                          'home.recommend_venue_subtitle'.tr(),
                          style: AppTextStyles.font12Regular.copyWith(
                            color: AppColors.onNavyMuted,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: AppColors.white,
                    size: 17,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
