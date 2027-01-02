import '../../../../core/widgets/sponsored_badge_widget.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_assets.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_icons.dart';
import '../../../../core/styles/app_shadows.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/utils/media_url.dart';
import 'home_pitch_lines_overlay_widget.dart';

class HomeNearbyPitchCardWidget extends StatelessWidget {
  const HomeNearbyPitchCardWidget({
    required this.venueId,
    required this.name,
    required this.price,
    required this.dist,
    required this.slot,
    required this.onTap,
    this.scrollController,
    this.reduceMotion = false,
    this.cardWidth = 222,
    this.fillWidth = false,
    this.imageUrl,
    this.isAvailableNow = false,
    this.sponsoredLabel,
    super.key,
  });

  final String venueId;
  final String name;
  final ScrollController? scrollController;
  final bool reduceMotion;
  final double cardWidth;
  final bool fillWidth;
  final String price;
  final String dist;
  final String slot;
  final VoidCallback onTap;

  /// Whether the venue has a free slot starting within the hour: shown as a
  /// live badge on the photo instead of buried in the text below.
  final bool isAvailableNow;

  /// Set for a promoted venue: shown as a badge on the photo so it is never
  /// mistaken for an organic result.
  final String? sponsoredLabel;

  /// The venue's cover photo; the built-in pattern shows until it loads, or
  /// when the venue has none.
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(20.r);
    final placeholder = SvgPicture.asset(
      AppAssets.pitchThumbWide,
      fit: BoxFit.cover,
    );
    final resolvedUrl = MediaUrl.resolve(imageUrl);
    final image = resolvedUrl == null || resolvedUrl.isEmpty
        ? placeholder
        : CachedNetworkImage(
            imageUrl: resolvedUrl,
            fit: BoxFit.cover,
            memCacheWidth: 700,
            placeholder: (_, _) => placeholder,
            errorWidget: (_, _, _) => placeholder,
          );
    // Do not attach one animation listener per card to the page scroll
    // controller. The nearby list can contain many cards and all of them
    // rebuilding on every scroll tick was a measurable jank source. The
    // image remains clipped and cached; motion is handled by page-level
    // transitions instead.
    final parallaxImage = image;

    return RepaintBoundary(
      child: Container(
        width: fillWidth ? double.infinity : cardWidth.w,
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: AppShadows.card,
        ),
        child: Material(
          color: colorScheme.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(color: colorScheme.outlineVariant),
          ),
          child: InkWell(
            onTap: onTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 88.h,
                  child: ClipRect(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        PositionedDirectional(
                          top: -24.h,
                          bottom: -24.h,
                          start: 0,
                          end: 0,
                          child: Hero(
                            tag: 'venue-$venueId',
                            child: parallaxImage,
                          ),
                        ),
                        if (scrollController != null)
                          const HomePitchLinesOverlayWidget(),
                        if (isAvailableNow)
                          PositionedDirectional(
                            top: 8.h,
                            start: 8.w,
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8.w,
                                vertical: 4.h,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.successFill,
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 6.r,
                                    height: 6.r,
                                    decoration: BoxDecoration(
                                      color: AppColors.cardBackground,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  vSpace(5),
                                  Text(
                                    'home.available_now'.tr(context: context),
                                    style: AppTextStyles.font11Regular.copyWith(
                                      color: AppColors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        if (price.isNotEmpty)
                          PositionedDirectional(
                            bottom: 8.h,
                            end: 8.w,
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 9.w,
                                vertical: 5.h,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.goldLight,
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Text(
                                price,
                                style: AppTextStyles.font12Bold.copyWith(
                                  color: AppColors.goldDark,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        if (sponsoredLabel != null)
                          PositionedDirectional(
                            top: 8.h,
                            end: 8.w,
                            child: SponsoredBadgeWidget(label: sponsoredLabel!),
                          ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 10.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: AppTextStyles.font14Bold.copyWith(
                          color: colorScheme.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      hSpace(4),
                      Row(
                        children: [
                          Icon(
                            AppIcons.locationOnOutlined,
                            size: 13.r,
                            color: AppColors.textMuted,
                          ),
                          vSpace(4),
                          Expanded(
                            child: Text(
                              dist,
                              style: AppTextStyles.font12Regular.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      hSpace(6),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 5.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.successLight,
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              AppIcons.scheduleRounded,
                              size: 12.r,
                              color: AppColors.successGreen,
                            ),
                            vSpace(5),
                            Expanded(
                              child: Text(
                                slot,
                                style: AppTextStyles.font11Bold.copyWith(
                                  color: AppColors.successGreen,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
