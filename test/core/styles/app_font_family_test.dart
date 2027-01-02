import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/app/app_locale.dart';
import 'package:mal3abk/core/styles/app_font_family.dart';

void main() {
  group('AppFontFamily', () {
    test('uses Thmanyah Serif Display for Arabic copy', () {
      expect(
        AppFontFamily.getFontFamily('ar'),
        AppFontFamily.thmanyahSerifDisplay,
      );
    });

    test('uses Clash Display for Latin copy', () {
      expect(AppFontFamily.getFontFamily('en'), AppFontFamily.clashDisplay);
    });

    test('current family follows the active app locale', () {
      AppLocale.update('en');
      expect(AppFontFamily.current, AppFontFamily.clashDisplay);

      AppLocale.update('ar');
      expect(AppFontFamily.current, AppFontFamily.thmanyahSerifDisplay);
    });

    test(
      'enables stylistic alternates and maps diacritic count to its set',
      () {
        expect(AppFontFamily.currentOpenTypeFeatures.single.feature, 'salt');
        expect(AppFontFamily.extendedDiacriticSetForCount(3).feature, 'ss03');
        expect(
          () => AppFontFamily.extendedDiacriticSetForCount(8),
          throwsRangeError,
        );
      },
    );
  });
}
