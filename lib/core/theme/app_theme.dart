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
      primary: AppColors.darkAccent,
      onPrimary: AppColors.black,
      primaryContainer: AppColors.darkSurface,
      onPrimaryContainer: AppColors.darkTextPrimary,
      secondary: AppColors.darkAccentStrong,
      onSecondary: AppColors.black,
      surface: AppColors.darkSurface,
      onSurface: AppColors.darkTextPrimary,
      surfaceContainerHighest: AppColors.darkInputBackground,
      outline: AppColors.darkBorder,
      outlineVariant: AppColors.darkBorder,
      error: AppColors.brandRed,
      onError: AppColors.white,
    ),
    scaffoldBackgroundColor: AppColors.darkPageBackground,
    canvasColor: AppColors.darkPageBackground,
    cardColor: AppColors.darkCardBackground,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.darkPageBackground,
      foregroundColor: AppColors.darkTextPrimary,
      iconTheme: IconThemeData(color: AppColors.darkTextPrimary),
      actionsIconTheme: IconThemeData(color: AppColors.darkTextPrimary),
      surfaceTintColor: Colors.transparent,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.darkSurface,
      modalBackgroundColor: AppColors.darkSurface,
      surfaceTintColor: Colors.transparent,
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: AppColors.darkSurface,
      surfaceTintColor: Colors.transparent,
    ),
    dividerTheme: const DividerThemeData(color: AppColors.darkBorder),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: AppColors.darkInputBackground,
      hintStyle: TextStyle(color: AppColors.darkTextMuted),
      labelStyle: TextStyle(color: AppColors.darkTextSecondary),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: AppColors.darkBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: AppColors.darkAccent, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: AppColors.brandRed),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: AppColors.brandRed, width: 1.5),
      ),
    ),
    listTileTheme: const ListTileThemeData(
      tileColor: AppColors.darkCardBackground,
      textColor: AppColors.darkTextPrimary,
      iconColor: AppColors.darkTextSecondary,
    ),
    popupMenuTheme: const PopupMenuThemeData(
      color: AppColors.darkSurface,
      textStyle: TextStyle(color: AppColors.darkTextPrimary),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: AppColors.darkSurface,
      contentTextStyle: TextStyle(color: AppColors.darkTextPrimary),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.darkInputBackground,
      selectedColor: AppColors.brandPrimaryLight,
      labelStyle: TextStyle(
        color: AppColors.darkTextPrimary,
        fontFamily: AppFontFamily.current,
        fontSize: 13.sp,
      ),
      side: const BorderSide(color: AppColors.darkBorder),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: const WidgetStatePropertyAll(AppColors.darkTextPrimary),
      trackColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected)
            ? AppColors.darkAccent
            : AppColors.darkBorder;
      }),
      trackOutlineColor: const WidgetStatePropertyAll(AppColors.darkBorder),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        foregroundColor: AppColors.darkTextPrimary,
        backgroundColor: AppColors.darkSurface,
        selectedBackgroundColor: AppColors.darkAccent,
        selectedForegroundColor: AppColors.black,
        side: const BorderSide(color: AppColors.darkBorder),
        shape: const RoundedRectangleBorder(borderRadius: _buttonRadius),
        textStyle: _buttonText,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.darkTextPrimary,
        backgroundColor: AppColors.darkSurface,
        side: const BorderSide(color: AppColors.darkBorder),
      ),
    ),
    textTheme: light.textTheme.apply(
      bodyColor: AppColors.darkTextPrimary,
      displayColor: AppColors.darkTextPrimary,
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
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.borderInput),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.focusedBorder, width: 1.5),
        ),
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
