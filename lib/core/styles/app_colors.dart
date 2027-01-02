import 'package:flutter/material.dart';

import '../theme/app_theme_preference.dart';

class AppColors {
  const AppColors._();

  /// The colours written as getters follow the chosen theme, like
  /// [AppTextStyles]. The constants look the same in both themes.
  static bool get _isDark => AppThemePreference.mode.value == ThemeMode.dark;

  // Official Brand Palette from Figma & Brand Kit
  // Primary Navy (Dark Header / Buttons / Active elements in Figma: #0F1B3D & #0F172A)
  static const Color brandNavy = Color(0xFF0F1B3D);

  /// Navy text and icons on a page or a card.
  static Color get navyText => _isDark ? darkTextPrimary : brandNavy;

  /// A navy shape with white content on a page or a card.
  static Color get navyFill => _isDark ? darkAccentStrong : brandNavy;

  /// A brand panel that becomes charcoal in dark mode.
  static Color get brandSurface => _isDark ? darkSurface : brandNavy;

  /// A raised brand panel that keeps its tonal hierarchy in dark mode.
  static Color get brandSurfaceRaised =>
      _isDark ? darkInputBackground : brandPrimaryLight;

  /// A deep brand backdrop that becomes the page charcoal in dark mode.
  static Color get brandSurfaceDeep =>
      _isDark ? darkPageBackground : brandPrimaryDark;
  static const Color brandPrimary = Color(0xFF0F1B3D);
  static const Color brandPrimaryDark = Color(0xFF071832);
  static const Color brandPrimaryLight = Color(0xFF1B2A52);
  static const List<Color> teamCreationPalette = [
    Color(0xFF2E55AD),
    Color(0xFF1B6E3E),
    accentGold,
    brandNavy,
    brandRed,
  ];
  static const List<String> teamCreationPaletteHex = [
    '#2E55AD',
    '#1B6E3E',
    '#F5B62B',
    '#0F1B3D',
    '#D63B2F',
  ];
  static const List<Color> teamAvatarPalette = [
    brandNavy,
    brandRed,
    pitchGreen,
    Color(0xFF7A4D00),
    brandPrimaryLight,
  ];

  static Color teamColorFromHex(String? value) {
    final index = teamCreationPaletteHex.indexOf(value?.toUpperCase() ?? '');
    return index < 0 ? brandRed : teamCreationPalette[index];
  }

  // Accent Red (CTA buttons / Cancel / Urgent badges: #D63B2F)
  static const Color brandRed = Color(0xFFD63B2F);

  /// Stadium blue used by the dark theme, matching the supplied reference.
  static const Color darkAccent = Color(0xFF3194EF);
  // A deeper blue supports white labels on filled controls and panels.
  static const Color darkAccentStrong = Color(0xFF155A9E);
  static Color get primaryAction => _isDark ? darkAccent : brandRed;
  static Color get onPrimaryAction => _isDark ? black : white;
  static Color get focusGlowLead => _isDark ? darkAccent : accentGold;
  static Color get focusGlowTrail => _isDark ? darkAccentStrong : brandRed;
  static const Color secondary = brandRed;

  /// Red text and icons on a page or a card.
  static Color get redAccentText =>
      _isDark ? const Color(0xFFFF7A6E) : brandRed;
  static Color get redLight =>
      _isDark ? const Color(0xFF3D1C24) : const Color(0xFFFDECEA);
  static Color get redBorder =>
      _isDark ? const Color(0xFF6E2F35) : const Color(0xFFF3C4BF);
  static Color get redDark =>
      _isDark ? const Color(0xFFFFB4AC) : const Color(0xFF8A1F17);
  static Color get redText =>
      _isDark ? const Color(0xFFFF9A90) : const Color(0xFFA8261C);

  // Status Green / Grass pitch (#1B6E3E, #287D4C, #2E8B55)
  static Color get successGreen =>
      _isDark ? const Color(0xFF9BDD4B) : const Color(0xFF1B6E3E);
  static Color get successLight =>
      _isDark ? const Color(0xFF1D2B17) : const Color(0xFFE5F5EB);
  static Color get successBorder =>
      _isDark ? const Color(0xFF40562A) : const Color(0xFFC3E8D0);

  /// A green shape with white content.
  static const Color successFill = Color(0xFF1B6E3E);
  static const Color pitchGreen = Color(0xFF287D4C);
  static const Color pitchGreenDark = Color(0xFF1E603A);
  static const Color pitchCardBase = Color(0xFF12231A);
  static const Color pitchCardHighlight = Color(0xFF1B3827);

  // Achievement / Warning Gold (#F5B62B, #FEF3D6, #7A4D00)
  static const Color accentGold = Color(0xFFF5B62B);
  static Color get goldLight =>
      _isDark ? const Color(0xFF3A2E12) : const Color(0xFFFEF3D6);
  static Color get goldDark =>
      _isDark ? const Color(0xFFF6C65A) : const Color(0xFF7A4D00);
  static Color get goldBorder =>
      _isDark ? const Color(0xFF6B5520) : const Color(0xFFF8E3AD);

  // On-navy text tones (Welcome / dark surfaces)
  static const Color onNavySuccess = Color(0xFFC3E8D0);
  static const Color onNavyMuted = Color(0xFFC5CCDB);
  static const Color onNavySubtle = Color(0xFFAEB7CA);
  static const Color redSoft = Color(0xFFE8574A);
  static const Color white10 = Color(0x1AFFFFFF);
  static const Color white30 = Color(0x4DFFFFFF);
  static const Color redShadow = Color(0x40D63B2F);

  static const Color navyShadow = Color(0x1A0F1B3D);
  static const Color navyShadow30 = Color(0x4D0F1B3D);
  static const Color navyShadow18 = Color(0x2E0F1B3D);
  static const Color navyShadow16 = Color(0x290F1B3D);
  static const Color navyShadow4 = Color(0x0A0F1B3D);
  static Color get goldText =>
      _isDark ? const Color(0xFFF8D889) : const Color(0xFF6B4400);
  static const Color pitchGreenLight = Color(0xFF2E8B55);
  static const Color offlineBanner = Color(0xFF3B4352);
  static const Color white40 = Color(0x66FFFFFF);
  static Color get chipBorder => _isDark ? darkBorder : const Color(0xFFDCE0E8);
  static Color get mapBackground =>
      _isDark ? const Color(0xFF1F2C43) : const Color(0xFFE6E9EE);
  static Color get mapPark =>
      _isDark ? const Color(0xFF1E3A30) : const Color(0xFFD5E3D3);
  static Color get mapLabel =>
      _isDark ? darkTextSecondary : const Color(0xFF6B7383);
  static const Color mapUserDot = Color(0xFF2B4FA8);
  static const Color navyShadow12 = Color(0x1F0F1B3D);
  static const Color navyShadow15 = Color(0x260F1B3D);
  static const Color navyShadow20 = Color(0x330F1B3D);
  static Color get textBody =>
      _isDark ? const Color(0xFFD5DDEA) : const Color(0xFF333B4A);
  static const Color white60 = Color(0x99FFFFFF);
  static Color get textDisabled =>
      _isDark ? const Color(0xFF6C7A93) : const Color(0xFF8A94AA);
  static Color get checkboxBorder =>
      _isDark ? darkTextMuted : const Color(0xFF9AA3B2);
  static Color get hintText =>
      _isDark ? darkTextMuted : const Color(0xFF757575);
  static const Color onNavySoft = Color(0xFFD5DBE7);
  static Color get successText =>
      _isDark ? const Color(0xFFB7E975) : const Color(0xFF155C33);
  static const Color white14 = Color(0x24FFFFFF);
  static const Color white25 = Color(0x40FFFFFF);
  static const Color white35 = Color(0x59FFFFFF);
  static Color get successBorderSoft =>
      _isDark ? const Color(0xFF25593E) : const Color(0xFFB9E2C8);
  static Color get tableHead =>
      _isDark ? const Color(0xFF202522) : const Color(0xFFF8F9FB);
  static const Color white8 = Color(0x14FFFFFF);
  static const Color white18 = Color(0x2EFFFFFF);
  static Color get lightSurfaceDeep =>
      _isDark ? darkBorder : const Color(0xFFDCE0EA);
  static Color get slotTentative =>
      _isDark ? darkInputBackground : const Color(0xFFEEF1F7);
  static const Color slotReviewBorder = Color(0xFFD9A21B);
  static Color get infoLight =>
      _isDark ? const Color(0xFF20291B) : const Color(0xFFEEF2FF);
  static Color get unreadBackground =>
      _isDark ? const Color(0xFF2A2233) : const Color(0xFFFFF7F6);
  static Color get chartMuted =>
      _isDark ? const Color(0xFF4B544E) : const Color(0xFFC9D3E6);

  // Neutral scale & Surfaces
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color transparent = Colors.transparent;

  // Backgrounds
  static Color get pageBackground =>
      _isDark ? darkPageBackground : const Color(0xFFF3F5F9);
  static Color get cardBackground =>
      _isDark ? darkCardBackground : const Color(0xFFFFFFFF);
  static Color get lightGrayBackground =>
      _isDark ? const Color(0xFF202522) : const Color(0xFFF4F5F7);
  static Color get lightSurface =>
      _isDark ? darkInputBackground : const Color(0xFFEEF0F5);

  // Charcoal surfaces and stadium-blue accents from the supplied reference.
  static const Color darkPageBackground = Color(0xFF0B0E0D);
  static const Color darkCardBackground = Color(0xFF171A18);
  static const Color darkSurface = Color(0xFF1D211F);
  static const Color darkInputBackground = Color(0xFF252A27);
  static const Color darkBorder = Color(0xFF363C38);
  static const Color darkTextPrimary = Color(0xFFF2F5F1);
  static const Color darkTextSecondary = Color(0xFFBCC4BE);
  static const Color darkTextMuted = Color(0xFF89938C);
  static const Color darkPlayCardStart = Color(0xFF1B3856);
  static const Color darkPlayCardEnd = Color(0xFF13283D);
  static const Color darkPlayCardBorder = Color(0xFF2B4B69);
  static const Color darkPitchBase = Color(0xFF111713);
  static const Color darkPitchStripe = Color(0xFF1A211C);
  static const Color darkPitchLine = Color(0xFF98A59B);

  // Text Colors
  static Color get textPrimary =>
      _isDark ? darkTextPrimary : const Color(0xFF0F172A);
  static Color get textSecondary =>
      _isDark ? darkTextSecondary : const Color(0xFF5B6475);
  static Color get textMuted =>
      _isDark ? darkTextMuted : const Color(0xFF737D91);
  static const Color textWhite = Color(0xFFFFFFFF);

  // Border & Divider Colors
  static Color get border => _isDark ? darkBorder : const Color(0xFFE4E7EC);
  static Color get borderCard => _isDark ? darkBorder : const Color(0xFFEDF0F5);
  static Color get borderInput =>
      _isDark ? const Color(0xFF48514A) : const Color(0xFFC9CFD9);
  static Color get focusedBorder =>
      _isDark ? darkAccent : const Color(0xFF0F1B3D);

  // Status mapping
  static Color get success => successGreen;
  static const Color error = brandRed;
  static const Color warning = accentGold;
  static const Color info = Color(0xFF3498DB);

  // Backward compatibility neutrals
  static const Color neutral50 = Color(0xFFFAFAFA);
  static const Color neutral100 = Color(0xFFF5F5F5);
  static const Color neutral200 = Color(0xFFE5E5E5);
  static const Color neutral300 = Color(0xFFD4D4D4);
  static const Color neutral400 = Color(0xFFA3A3A3);
  static const Color neutral500 = Color(0xFF737373);
  static const Color neutral600 = Color(0xFF525252);
  static const Color neutral700 = Color(0xFF404040);
  static const Color neutral800 = Color(0xFF262626);
  static const Color neutral900 = Color(0xFF171717);
}
