import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/extensions/app_display_extensions.dart';

void main() {
  test('whole pounds show no decimals', () {
    expect(250.0.toLocalizedAmount('en'), '250');
    expect(250.toLocalizedAmount('ar'), '٢٥٠');
    expect(0.toLocalizedAmount('ar'), '٠');
  });

  test('piasters are kept, so 250 - 37.5 reads 212.5', () {
    expect(37.5.toLocalizedAmount('en'), '37.50');
    expect(212.5.toLocalizedAmount('ar'), '٢١٢٫٥٠');
    expect(63.75.toLocalizedAmount('ar'), '٦٣٫٧٥');
  });

  test('calculation noise is not shown as piasters', () {
    expect((0.1 + 0.2 + 99.7).toLocalizedAmount('en'), '100');
    expect(99.999.toLocalizedAmount('en'), '100');
  });
}
