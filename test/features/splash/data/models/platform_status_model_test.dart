import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/features/splash/data/models/platform_status_model.dart';

void main() {
  group('PlatformStatusModel', () {
    test('reads the minimum supported version from the public status', () {
      final model = PlatformStatusModel.fromJson({
        'maintenance': false,
        'message': null,
        'enabledFeatures': ['reviews'],
        'minSupportedVersion': '1.1.6',
      });

      expect(model.minSupportedVersion, '1.1.6');
      expect(model.enabledFeatures, ['reviews']);
    });

    test('defaults the version minimum when an older API omits the field', () {
      final model = PlatformStatusModel.fromJson({
        'maintenance': false,
        'enabledFeatures': <String>[],
      });

      expect(model.minSupportedVersion, '0.0.0');
    });
  });
}
