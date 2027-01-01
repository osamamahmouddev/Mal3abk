import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/styles/app_colors.dart';
import 'package:mal3abk/core/theme/app_theme.dart';
import 'package:mal3abk/core/theme/app_theme_preference.dart';

void main() {
  tearDown(() => AppThemePreference.mode.value = ThemeMode.light);

  test('light mode preserves the brand palette', () {
    AppThemePreference.mode.value = ThemeMode.light;

    expect(AppColors.pageBackground, const Color(0xFFF3F5F9));
    expect(AppColors.brandSurface, AppColors.brandNavy);
    expect(AppColors.navyFill, AppColors.brandNavy);
    expect(AppColors.primaryAction, AppColors.brandRed);
    expect(AppTheme.light.brightness, Brightness.light);
  });

  test('dark mode uses charcoal surfaces and stadium-blue actions', () {
    AppThemePreference.mode.value = ThemeMode.dark;

    expect(AppColors.pageBackground, const Color(0xFF0B0E0D));
    expect(AppColors.cardBackground, const Color(0xFF171A18));
    expect(AppColors.brandSurface, AppColors.darkSurface);
    expect(AppColors.navyFill, const Color(0xFF155A9E));
    expect(AppColors.primaryAction, const Color(0xFF3194EF));
    expect(AppColors.focusGlowLead, const Color(0xFF3194EF));
    expect(AppTheme.dark.colorScheme.secondary, const Color(0xFF155A9E));
    expect(AppTheme.dark.colorScheme.onSecondary, AppColors.white);
    expect(AppTheme.dark.colorScheme.primary, const Color(0xFF3194EF));
    expect(AppColors.darkPlayCardStart, const Color(0xFF1B3856));
    expect(AppColors.darkPlayCardEnd, const Color(0xFF13283D));
    expect(AppTheme.dark.brightness, Brightness.dark);
  });
}
