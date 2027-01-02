import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/routes/routes.dart';
import 'package:mal3abk/features/teams/presentation/widgets/team_stories_feed_widget.dart';

import '../../../../helpers/player_api_fixtures.dart';
import '../../../../helpers/screen_harness.dart';

void main() {
  setUpAll(ScreenHarness.setUpAll);

  testWidgets('stories are shown only on the My Teams tab', (tester) async {
    ScreenHarness.answerWith(const PlayerApiFixtures().respond);
    await ScreenHarness.open(
      tester,
      ScreenDevice.phone,
      routeName: AppRoutes.myTeams,
      tall: 1800,
    );
    await ScreenHarness.settle(tester);

    expect(find.byType(TeamStoriesFeedWidget), findsOneWidget);

    await tester.tap(find.text('التحديات'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(TeamStoriesFeedWidget), findsNothing);

    await tester.tap(find.text('اكتشف فرق'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(TeamStoriesFeedWidget), findsNothing);

    await tester.tap(find.text('فرقي'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(TeamStoriesFeedWidget), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
