import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import 'app_colors.dart';
import 'app_font_family.dart';
import '../theme/app_theme_preference.dart';

class AppTextStyles {
  const AppTextStyles._();

  static Color get primaryTextColor =>
      AppThemePreference.mode.value == ThemeMode.dark
      ? const Color(0xFFF2F5FA)
      : AppColors.textPrimary;
  static Color get secondaryTextColor =>
      AppThemePreference.mode.value == ThemeMode.dark
      ? const Color(0xFFB7C4D8)
      : AppColors.textSecondary;

  // Headings
  static TextStyle get font56Bold => TextStyle(
    fontFamily: AppFontFamily.current,
    fontSize: 56.sp,
    fontWeight: FontWeight.w700,
    height: 1.1,
    color: primaryTextColor,
  );

  static TextStyle get font28Bold => TextStyle(
    fontFamily: AppFontFamily.current,
    fontSize: 28.sp,
    fontWeight: FontWeight.w700,
    color: primaryTextColor,
  );

  static TextStyle get font17Bold => TextStyle(
    fontFamily: AppFontFamily.current,
    fontSize: 17.sp,
    fontWeight: FontWeight.w700,
    color: primaryTextColor,
  );

  static TextStyle get font26Bold => TextStyle(
    fontFamily: AppFontFamily.current,
    fontSize: 26.sp,
    fontWeight: FontWeight.w700,
    color: primaryTextColor,
  );

  static TextStyle get font21Bold => TextStyle(
    fontFamily: AppFontFamily.current,
    fontSize: 21.sp,
    fontWeight: FontWeight.w700,
    color: primaryTextColor,
  );

  static TextStyle get font24Bold => TextStyle(
    fontFamily: AppFontFamily.current,
    fontSize: 24.sp,
    fontWeight: FontWeight.w700,
    color: primaryTextColor,
  );

  static TextStyle get font22Bold => TextStyle(
    fontFamily: AppFontFamily.current,
    fontSize: 22.sp,
    fontWeight: FontWeight.w700,
    color: primaryTextColor,
  );

  static TextStyle get font20Bold => TextStyle(
    fontFamily: AppFontFamily.current,
    fontSize: 20.sp,
    fontWeight: FontWeight.w700,
    color: primaryTextColor,
  );

  static TextStyle get font20SemiBold => TextStyle(
    fontFamily: AppFontFamily.current,
    fontSize: 20.sp,
    fontWeight: FontWeight.w600,
    color: primaryTextColor,
  );

  static TextStyle get font18Bold => TextStyle(
    fontFamily: AppFontFamily.current,
    fontSize: 18.sp,
    fontWeight: FontWeight.w700,
    color: primaryTextColor,
  );

  static TextStyle get font18SemiBold => TextStyle(
    fontFamily: AppFontFamily.current,
    fontSize: 18.sp,
    fontWeight: FontWeight.w600,
    color: primaryTextColor,
  );

  // Subtitles / Labels
  static TextStyle get font16Bold => TextStyle(
    fontFamily: AppFontFamily.current,
    fontSize: 16.sp,
    fontWeight: FontWeight.w700,
    color: primaryTextColor,
  );

  static TextStyle get font16SemiBold => TextStyle(
    fontFamily: AppFontFamily.current,
    fontSize: 16.sp,
    fontWeight: FontWeight.w600,
    color: primaryTextColor,
  );

  static TextStyle get font16Medium => TextStyle(
    fontFamily: AppFontFamily.current,
    fontSize: 16.sp,
    fontWeight: FontWeight.w500,
    color: primaryTextColor,
  );

  static TextStyle get font16Regular => TextStyle(
    fontFamily: AppFontFamily.current,
    fontSize: 16.sp,
    fontWeight: FontWeight.w400,
    color: primaryTextColor,
  );

  static TextStyle get font15Bold => TextStyle(
    fontFamily: AppFontFamily.current,
    fontSize: 15.sp,
    fontWeight: FontWeight.w700,
    color: primaryTextColor,
  );

  static TextStyle get font15SemiBold => TextStyle(
    fontFamily: AppFontFamily.current,
    fontSize: 15.sp,
    fontWeight: FontWeight.w600,
    color: primaryTextColor,
  );

  static TextStyle get font15Regular => TextStyle(
    fontFamily: AppFontFamily.current,
    fontSize: 15.sp,
    fontWeight: FontWeight.w400,
    color: primaryTextColor,
  );

  static TextStyle get font17Regular => TextStyle(
    fontFamily: AppFontFamily.current,
    fontSize: 17.sp,
    fontWeight: FontWeight.w400,
    color: primaryTextColor,
  );

  static TextStyle get font44Bold => TextStyle(
    fontFamily: AppFontFamily.current,
    fontSize: 44.sp,
    fontWeight: FontWeight.w700,
    color: primaryTextColor,
  );

  static TextStyle get font14Bold => TextStyle(
    fontFamily: AppFontFamily.current,
    fontSize: 14.sp,
    fontWeight: FontWeight.w700,
    color: primaryTextColor,
  );

  static TextStyle get font14SemiBold => TextStyle(
    fontFamily: AppFontFamily.current,
    fontSize: 14.sp,
    fontWeight: FontWeight.w600,
    color: primaryTextColor,
  );

  static TextStyle get font14Medium => TextStyle(
    fontFamily: AppFontFamily.current,
    fontSize: 14.sp,
    fontWeight: FontWeight.w500,
    color: primaryTextColor,
  );

  static TextStyle get font14Regular => TextStyle(
    fontFamily: AppFontFamily.current,
    fontSize: 14.sp,
    fontWeight: FontWeight.w400,
    color: secondaryTextColor,
  );

  // Body & Details
  static TextStyle get font13Bold => TextStyle(
    fontFamily: AppFontFamily.current,
    fontSize: 13.sp,
    fontWeight: FontWeight.w700,
    color: primaryTextColor,
  );

  static TextStyle get font13SemiBold => TextStyle(
    fontFamily: AppFontFamily.current,
    fontSize: 13.sp,
    fontWeight: FontWeight.w600,
    color: primaryTextColor,
  );

  static TextStyle get font13Regular => TextStyle(
    fontFamily: AppFontFamily.current,
    fontSize: 13.sp,
    fontWeight: FontWeight.w400,
    color: secondaryTextColor,
  );

  // Small & Captions
  static TextStyle get font12Bold => TextStyle(
    fontFamily: AppFontFamily.current,
    fontSize: 12.sp,
    fontWeight: FontWeight.w700,
    color: primaryTextColor,
  );

  static TextStyle get font12SemiBold => TextStyle(
    fontFamily: AppFontFamily.current,
    fontSize: 12.sp,
    fontWeight: FontWeight.w600,
    color: primaryTextColor,
  );

  static TextStyle get font12Medium => TextStyle(
    fontFamily: AppFontFamily.current,
    fontSize: 12.sp,
    fontWeight: FontWeight.w500,
    color: secondaryTextColor,
  );

  static TextStyle get font12Regular => TextStyle(
    fontFamily: AppFontFamily.current,
    fontSize: 12.sp,
    fontWeight: FontWeight.w400,
    color: secondaryTextColor,
  );

  // Micro / Tags
  static TextStyle get font10Regular => TextStyle(
    fontFamily: AppFontFamily.current,
    fontSize: 10.sp,
    fontWeight: FontWeight.w400,
    color: secondaryTextColor,
  );

  static TextStyle get font10Bold => TextStyle(
    fontFamily: AppFontFamily.current,
    fontSize: 10.sp,
    fontWeight: FontWeight.w700,
    color: secondaryTextColor,
  );

  static TextStyle get font11Bold => TextStyle(
    fontFamily: AppFontFamily.current,
    fontSize: 11.sp,
    fontWeight: FontWeight.w700,
    color: primaryTextColor,
  );

  static TextStyle get font11Regular => TextStyle(
    fontFamily: AppFontFamily.current,
    fontSize: 11.sp,
    fontWeight: FontWeight.w400,
    color: secondaryTextColor,
  );
}
