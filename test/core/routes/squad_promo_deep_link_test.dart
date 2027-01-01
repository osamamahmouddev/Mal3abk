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

    test('accepts the bare path Android hands over on a cold start', () {
      expect(SquadPromoDeepLink.codeFrom('/squad-promo/$code'), code);
    });

    test('shares a link on the API host', () {
      expect(
        SquadPromoDeepLink.share('https://api.example.test/', code),
        'https://api.example.test/squad-promo/$code',
      );
    });

    test('rejects untrusted hosts, wrong paths and malformed codes', () {
      expect(
        SquadPromoDeepLink.codeFrom('https://evil.test/squad-promo/$code'),
        isNull,
      );
      expect(
        SquadPromoDeepLink.codeFrom(
          'malabak-staging://elsewhere/squad-promo/$code',
        ),
        isNull,
      );
      expect(
        SquadPromoDeepLink.codeFrom('malabak-staging://app/squad-promo/short'),
        isNull,
      );
    });
  });
}
