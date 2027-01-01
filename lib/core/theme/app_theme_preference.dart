import 'package:flutter/material.dart';

import '../local_storage/secure_storage.dart';

class AppThemePreference {
  AppThemePreference._();

  static const key = 'app_dark_mode';
  static final mode = ValueNotifier<ThemeMode>(ThemeMode.dark);

  static Future<void> load() async {
    final isDark = await SharedPrefHelper.getNullableBool(key) ?? true;
    mode.value = isDark ? ThemeMode.dark : ThemeMode.light;
  }

  static Future<void> setDark(bool enabled) async {
    await SharedPrefHelper.setData(key, enabled);
    mode.value = enabled ? ThemeMode.dark : ThemeMode.light;
  }
}
