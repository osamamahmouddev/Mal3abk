// ignore: unnecessary_import
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../animations/app_page_transitions_builder.dart';
import '../styles/app_colors.dart';
import '../styles/app_font_family.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData get dark => light.copyWith(
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.accentGold,
      secondary: AppColors.brandRed,
      surface: Color(0xFF18243A),
      onSurface: Color(0xFFF2F5FA),
    ),
    scaffoldBackgroundColor: const Color(0xFF0B1425),
    canvasColor: const Color(0xFF18243A),
    cardColor: const Color(0xFF18243A),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF0B1425),
      foregroundColor: Color(0xFFF2F5FA),
      iconTheme: IconThemeData(color: Color(0xFFF2F5FA)),
    ),
    dialogTheme: const DialogThemeData(backgroundColor: Color(0xFF18243A)),
    dividerTheme: const DividerThemeData(color: Color(0xFF344159)),
    chipTheme: ChipThemeData(
      backgroundColor: const Color(0xFF24324A),
      selectedColor: AppColors.brandPrimaryLight,
      labelStyle: TextStyle(
        color: const Color(0xFFF2F5FA),
        fontFamily: AppFontFamily.current,
        fontSize: 13.sp,
      ),
      side: const BorderSide(color: Color(0xFF344159)),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: const Color(0xFFF2F5FA),
        backgroundColor: const Color(0xFF18243A),
        side: const BorderSide(color: Color(0xFF344159)),
      ),
    ),
    textTheme: light.textTheme.apply(
      bodyColor: const Color(0xFFF2F5FA),
      displayColor: const Color(0xFFF2F5FA),
    ),
  );

  static ThemeData get light {
    const defaultBorderRadius = BorderRadius.all(Radius.circular(16));

    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.brandPrimary,
        primary: AppColors.brandPrimary,
        secondary: AppColors.brandRed,
        surface: AppColors.white,
      ),
      scaffoldBackgroundColor: AppColors.pageBackground,
      canvasColor: AppColors.white,
      cardColor: AppColors.cardBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.pageBackground,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: AppColors.textPrimary),
      ),
      chipTheme: _chip,
      switchTheme: _switch,
      segmentedButtonTheme: _segmentedButton,
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.brandNavy,
          backgroundColor: AppColors.white,
          side: const BorderSide(color: AppColors.borderInput),
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          shape: const RoundedRectangleBorder(borderRadius: _buttonRadius),
          textStyle: _buttonText,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          shape: const RoundedRectangleBorder(borderRadius: _buttonRadius),
          textStyle: _buttonText,
        ),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.border),
      dialogTheme: const DialogThemeData(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: defaultBorderRadius),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: AppPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      useMaterial3: true,
      fontFamily: AppFontFamily.current,
      fontFamilyFallback: const [
        AppFontFamily.thmanyahSans,
        AppFontFamily.clashDisplay,
      ],
    );
  }

  static const _buttonRadius = BorderRadius.all(Radius.circular(12));
  static TextStyle get _buttonText => TextStyle(
    fontFamily: AppFontFamily.current,
    fontSize: 14.sp,
    fontWeight: FontWeight.w600,
  );

  /// Selected chips are navy with white text, like [CustomChipWidget]. A
  /// selected chip stays navy when disabled, so a read-only choice is clear.
  static ChipThemeData get _chip => ChipThemeData(
    color: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) return AppColors.brandNavy;
      return states.contains(WidgetState.disabled)
          ? AppColors.lightGrayBackground
          : AppColors.white;
    }),
    labelStyle: TextStyle(
      fontFamily: AppFontFamily.current,
      fontSize: 13.sp,
      fontWeight: FontWeight.w500,
      color: WidgetStateColor.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return AppColors.white;
        return states.contains(WidgetState.disabled)
            ? AppColors.textMuted
            : AppColors.textPrimary;
      }),
    ),
    side: WidgetStateBorderSide.resolveWith(
      (states) => BorderSide(
        color: states.contains(WidgetState.selected)
            ? AppColors.brandNavy
            : AppColors.borderInput,
      ),
    ),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(10)),
    ),
    checkmarkColor: AppColors.white,
    showCheckmark: false,
  );

  static final SwitchThemeData _switch = SwitchThemeData(
    thumbColor: const WidgetStatePropertyAll(AppColors.white),
    trackColor: WidgetStateProperty.resolveWith((states) {
      final on = states.contains(WidgetState.selected);
      if (states.contains(WidgetState.disabled)) {
        return on ? AppColors.textDisabled : AppColors.border;
      }
      return on ? AppColors.brandNavy : AppColors.checkboxBorder;
    }),
    trackOutlineColor: const WidgetStatePropertyAll(AppColors.transparent),
  );

  static SegmentedButtonThemeData get _segmentedButton =>
      SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          selectedBackgroundColor: AppColors.brandNavy,
          selectedForegroundColor: AppColors.white,
          side: const BorderSide(color: AppColors.borderInput),
          shape: const RoundedRectangleBorder(borderRadius: _buttonRadius),
          textStyle: _buttonText,
        ),
      );
}
