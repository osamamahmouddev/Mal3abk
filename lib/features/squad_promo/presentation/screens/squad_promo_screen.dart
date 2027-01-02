import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/widgets/custom_app_bar_widget.dart';
import '../widgets/squad_promo_content_bloc_builder.dart';
import '../widgets/squad_promo_coupon_banner_widget.dart';

class SquadPromoScreen extends StatelessWidget {
  const SquadPromoScreen({required this.shareBaseUrl, super.key});

  final String shareBaseUrl;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: CustomAppBarWidget(
        title: 'squad_promo.title'.tr(context: context),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(16.w, 12.h, 16.w, 0),
              child: SquadPromoCouponBannerWidget(
                title: 'squad_promo.coupon_title'.tr(context: context),
                details: 'squad_promo.coupon_booking_details'.tr(
                  context: context,
                ),
                discountPercent: 15,
              ),
            ),
            hSpace(12),
            Expanded(
              child: SquadPromoContentBlocBuilder(shareBaseUrl: shareBaseUrl),
            ),
          ],
        ),
      ),
    );
  }
}
