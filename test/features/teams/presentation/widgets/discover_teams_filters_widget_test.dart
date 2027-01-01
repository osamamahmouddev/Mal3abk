import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/features/teams/data/models/team_discovery_filters.dart';
import 'package:mal3abk/features/teams/presentation/widgets/discover_teams_filters_widget.dart';

void main() {
  testWidgets('shows and animates the applied filter indicator', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('ar')],
        path: 'assets/translations',
        fallbackLocale: const Locale('ar'),
        startLocale: const Locale('ar'),
        useOnlyLangCode: true,
        child: ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          builder: (context, _) => MaterialApp(
            localizationsDelegates: context.localizationDelegates,
            supportedLocales: context.supportedLocales,
            locale: context.locale,
            home: Scaffold(
              body: Center(
                child: DiscoverTeamsFiltersWidget(
                  filters: const TeamDiscoveryFilters(
                    city: 'Cairo',
                    governorate: 'Cairo',
                    district: 'Helwan',
                  ),
                  onApply: (_) {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
    for (var attempt = 0; attempt < 20; attempt++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 50));
      if (find.byType(IconButton).evaluate().isNotEmpty) break;
    }

    final button = tester.widget<IconButton>(find.byType(IconButton));
    final animatedIcon = button.icon as AnimatedBuilder;
    final iconStack = animatedIcon.child as Stack;
    expect(iconStack.children.whereType<PositionedDirectional>(), hasLength(1));
    final transformFinder = find.descendant(
      of: find.byType(IconButton),
      matching: find.byType(Transform),
    );
    final angleBefore = tester.widget<Transform>(transformFinder);
    await tester.pump(const Duration(milliseconds: 2350));
    final angleAfter = tester.widget<Transform>(transformFinder);

    expect(
      angleAfter.transform.storage[1],
      isNot(angleBefore.transform.storage[1]),
    );
    expect(tester.takeException(), isNull);
  });
}
