import 'package:flutter/material.dart';

import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_icons.dart';

/// Icon and tint for a notification category sent by the server.
class NotificationCategoryIcon {
  const NotificationCategoryIcon._();

  static (IconData?, Color) of(String category) => switch (category) {
    'Bookings' => (AppIcons.eventAvailableRounded, AppColors.successGreen),
    'Payments' => (AppIcons.receiptLongRounded, AppColors.goldDark),
    'Teams' => (null, AppColors.navyText),
    'Security' => (AppIcons.shieldRounded, AppColors.brandRed),
    'Venues' => (AppIcons.stadiumRounded, AppColors.navyText),
    _ => (AppIcons.notificationsRounded, AppColors.textBody),
  };
}
