import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/routes/squad_promo_deep_link.dart';

void main() {
  group('SquadPromoDeepLink', () {
    const code = '0123456789ABCDEF0123456789ABCDEF';

    test('accepts the staging app link and campaign web link', () {
      expect(
        SquadPromoDeepLink.codeFrom('malabak-staging://app/squad-promo/$code'),
        code,
      );
      expect(
        SquadPromoDeepLink.codeFrom(
          'https://api.example.test/squad-promo/$code',
          webHosts: {'api.example.test'},
        ),
        code,
      );
    });

    test('rejects untrusted hosts, wrong paths and malformed codes', () {
      expect(
        SquadPromoDeepLink.codeFrom('https://evil.test/squad-promo/$code'),
        isNull,
      );
      expect(
        SquadPromoDeepLink.codeFrom('malabak-staging://elsewhere/squad-promo/$code'),
        isNull,
      );
      expect(
        SquadPromoDeepLink.codeFrom('malabak-staging://app/squad-promo/short'),
        isNull,
      );
    });
  });
}
