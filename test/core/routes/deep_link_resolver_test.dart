import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/routes/deep_link_resolver.dart';
import 'package:mal3abk/core/routes/routes.dart';

void main() {
  test('campaign destinations resolve only approved app screens', () {
    expect(DeepLinkResolver.resolve('malabak://home')?.route, AppRoutes.main);
    expect(
      DeepLinkResolver.resolve('malabak://explore')?.route,
      AppRoutes.exploreList,
    );
    expect(
      DeepLinkResolver.resolve('malabak://teams')?.route,
      AppRoutes.myTeams,
    );
    expect(DeepLinkResolver.resolve('malabak://teams/unexpected'), isNull);
    expect(DeepLinkResolver.resolve('https://teams'), isNull);
  });
  test('resolves support ticket notification deep links', () {
    final target = DeepLinkResolver.resolve(
      'malabak://support/tickets/5bd8f1c8-0a25-4e8f-9f9b-48c4a5a4c2f4',
    );

    expect(target?.route, AppRoutes.supportTicketThread);
    expect(target?.arguments, '5bd8f1c8-0a25-4e8f-9f9b-48c4a5a4c2f4');
  });
}
