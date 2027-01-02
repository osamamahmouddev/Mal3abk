import 'dart:ui' show FontFeature;

import '../app/app_locale.dart';

class AppFontFamily {
  const AppFontFamily._();

  static const String clashDisplay = 'ClashDisplay';
  static const String thmanyahSans = 'thmanyah sans';
  static const String thmanyahSerifDisplay = 'ThmanyahSerifDisplay';

  static String get current => getFontFamily(AppLocale.currentLanguage);

  /// The guide recommends stylistic alternates for Thmanyah glyph forms.
  static const List<FontFeature> currentOpenTypeFeatures = [
    FontFeature.stylisticAlternates(),
  ];

  /// Thmanyah Sans uses ss01-ss07 to extend diacritic marks by count.
  static FontFeature extendedDiacriticSetForCount(int markCount) {
    if (markCount < 1 || markCount > 7) {
      throw RangeError.range(markCount, 1, 7, 'markCount');
    }
    return FontFeature.stylisticSet(markCount);
  }

  static String getFontFamily(String languageCode) {
    if (languageCode == 'ar') {
      return thmanyahSerifDisplay;
    }
    return clashDisplay;
  }
}
