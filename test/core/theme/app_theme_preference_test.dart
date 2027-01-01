import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/theme/app_theme_preference.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  tearDown(() {
    AppThemePreference.mode.value = ThemeMode.dark;
  });

  test('defaults to dark mode when no preference has been saved', () async {
    SharedPreferences.setMockInitialValues({});

    await AppThemePreference.load();

    expect(AppThemePreference.mode.value, ThemeMode.dark);
  });

  test('keeps a saved light mode preference', () async {
    SharedPreferences.setMockInitialValues({AppThemePreference.key: false});

    await AppThemePreference.load();

    expect(AppThemePreference.mode.value, ThemeMode.light);
  });

  test('keeps a saved dark mode preference', () async {
    SharedPreferences.setMockInitialValues({AppThemePreference.key: true});

    await AppThemePreference.load();

    expect(AppThemePreference.mode.value, ThemeMode.dark);
  });
}
