import 'package:flutter/material.dart';

class AppColors {
  const AppColors._();

  // Official Brand Palette from Figma & Brand Kit
  // Primary Navy (Dark Header / Buttons / Active elements in Figma: #0F1B3D & #0F172A)
  static const Color brandNavy = Color(0xFF0F1B3D);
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
    goldDark,
    brandPrimaryLight,
  ];

  static Color teamColorFromHex(String? value) {
    final index = teamCreationPaletteHex.indexOf(value?.toUpperCase() ?? '');
    return index < 0 ? brandRed : teamCreationPalette[index];
  }

  // Accent Red (CTA buttons / Cancel / Urgent badges: #D63B2F)
  static const Color brandRed = Color(0xFFD63B2F);

  /// Warm accent used by the dark theme so primary actions stay visible on
  /// charcoal surfaces without changing the existing light theme branding.
  static const Color darkAccent = Color(0xFFFF8A4C);
  static const Color darkAccentStrong = Color(0xFFFF6B3D);
  static const Color secondary = brandRed;
  static const Color redLight = Color(0xFFFDECEA);
  static const Color redBorder = Color(0xFFF3C4BF);
  static const Color redDark = Color(0xFF8A1F17);
  static const Color redText = Color(0xFFA8261C);

  // Status Green / Grass pitch (#1B6E3E, #287D4C, #2E8B55)
  static const Color successGreen = Color(0xFF1B6E3E);
  static const Color successLight = Color(0xFFE5F5EB);
  static const Color successBorder = Color(0xFFC3E8D0);
  static const Color pitchGreen = Color(0xFF287D4C);
  static const Color pitchGreenDark = Color(0xFF1E603A);
  static const Color pitchCardBase = Color(0xFF12231A);
  static const Color pitchCardHighlight = Color(0xFF1B3827);

  // Achievement / Warning Gold (#F5B62B, #FEF3D6, #7A4D00)
  static const Color accentGold = Color(0xFFF5B62B);
  static const Color goldLight = Color(0xFFFEF3D6);
  static const Color goldDark = Color(0xFF7A4D00);
  static const Color goldBorder = Color(0xFFF8E3AD);

  // On-navy text tones (Welcome / dark surfaces)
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
  static const Color goldText = Color(0xFF6B4400);
  static const Color pitchGreenLight = Color(0xFF2E8B55);
  static const Color offlineBanner = Color(0xFF3B4352);
  static const Color white40 = Color(0x66FFFFFF);
  static const Color chipBorder = Color(0xFFDCE0E8);
  static const Color mapBackground = Color(0xFFE6E9EE);
  static const Color mapPark = Color(0xFFD5E3D3);
  static const Color mapLabel = Color(0xFF6B7383);
  static const Color mapUserDot = Color(0xFF2B4FA8);
  static const Color navyShadow12 = Color(0x1F0F1B3D);
  static const Color navyShadow15 = Color(0x260F1B3D);
  static const Color navyShadow20 = Color(0x330F1B3D);
  static const Color textBody = Color(0xFF333B4A);
  static const Color white60 = Color(0x99FFFFFF);
  static const Color textDisabled = Color(0xFF8A94AA);
  static const Color checkboxBorder = Color(0xFF9AA3B2);
  static const Color hintText = Color(0xFF757575);
  static const Color onNavySoft = Color(0xFFD5DBE7);
  static const Color successText = Color(0xFF155C33);
  static const Color white14 = Color(0x24FFFFFF);
  static const Color white25 = Color(0x40FFFFFF);
  static const Color white35 = Color(0x59FFFFFF);
  static const Color successBorderSoft = Color(0xFFB9E2C8);
  static const Color tableHead = Color(0xFFF8F9FB);
  static const Color white8 = Color(0x14FFFFFF);
  static const Color white18 = Color(0x2EFFFFFF);
  static const Color lightSurfaceDeep = Color(0xFFDCE0EA);
  static const Color slotTentative = Color(0xFFEEF1F7);
  static const Color slotReviewBorder = Color(0xFFD9A21B);
  static const Color infoLight = Color(0xFFEEF2FF);
  static const Color unreadBackground = Color(0xFFFFF7F6);
  static const Color chartMuted = Color(0xFFC9D3E6);

  // Neutral scale & Surfaces
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color transparent = Colors.transparent;

  // Backgrounds
  static const Color pageBackground = Color(0xFFF3F5F9);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color lightGrayBackground = Color(0xFFF4F5F7);
  static const Color lightSurface = Color(0xFFEEF0F5);

  // Dark-mode surfaces use the original navy family instead of flat black.
  static const Color darkPageBackground = Color(0xFF0B1425);
  static const Color darkCardBackground = Color(0xFF18243A);
  static const Color darkSurface = Color(0xFF18243A);
  static const Color darkInputBackground = Color(0xFF24324A);
  static const Color darkBorder = Color(0xFF344159);
  static const Color darkTextPrimary = Color(0xFFF2F5FA);
  static const Color darkTextSecondary = Color(0xFFB7C4D8);
  static const Color darkTextMuted = Color(0xFF7F8DA6);

  // Text Colors
  static const Color textPrimary = Color(0xFF0F172A); // Main dark text
  static const Color textSecondary = Color(0xFF5B6475); // Muted / subtitle text
  static const Color textMuted = Color(0xFF737D91);
  static const Color textWhite = Color(0xFFFFFFFF);

  // Border & Divider Colors
  static const Color border = Color(0xFFE4E7EC);
  static const Color borderCard = Color(0xFFEDF0F5);
  static const Color borderInput = Color(0xFFC9CFD9);
  static const Color focusedBorder = Color(0xFF0F1B3D);

  // Status mapping
  static const Color success = successGreen;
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
