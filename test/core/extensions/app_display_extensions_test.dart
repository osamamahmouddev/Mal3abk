import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/extensions/app_display_extensions.dart';

void main() {
  group('DisplaySafeString', () {
    test('replaces isolated high and low surrogates', () {
      final malformed = String.fromCharCodes([
        0x41,
        0xD800,
        0x42,
        0xDC00,
        0x43,
      ]);

      expect(
        malformed.toDisplaySafeString(),
        'A\uFFFDB\uFFFD'
        'C',
      );
    });

    test('preserves valid surrogate pairs and Arabic text', () {
      final text = 'أهلاً ${String.fromCharCode(0x1F3C6)}';

      expect(text.toDisplaySafeString(), text);
    });
  });
}
