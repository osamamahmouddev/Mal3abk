import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/features/teams/data/models/team_discovery_model.dart';
import 'package:mal3abk/features/teams/presentation/widgets/discover_team_card_widget.dart';
import 'package:mal3abk/features/reference/domain/repos/reference_repo.dart';
import 'package:mal3abk/features/reference/presentation/cubit/governorates_cubit.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockReferenceRepo extends Mock implements ReferenceRepo {}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('English team card wraps recent form on a narrow screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    const card = DiscoverTeamCardWidget(
      team: TeamDiscoveryModel(
        id: 'team-1',
        name: 'Long English Football Team Name',
        city: 'Cairo',
        governorate: 'Cairo',
        rating: 1200,
        memberCount: 20,
        matchesPlayed: 5,
        isRecruiting: true,
        isOpenForChallenges: true,
        canBeChallenged: true,
        lastFiveResults: ['win', 'loss', 'draw', 'win', 'loss'],
      ),
      isMyTeam: false,
    );

    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('en')],
        path: 'assets/translations',
        fallbackLocale: const Locale('en'),
        startLocale: const Locale('en'),
        useOnlyLangCode: true,
        child: ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          builder: (context, _) => MaterialApp(
            localizationsDelegates: context.localizationDelegates,
            supportedLocales: context.supportedLocales,
            locale: context.locale,
            home: BlocProvider(
              create: (_) =>
                  GovernoratesCubit(referenceRepo: MockReferenceRepo()),
              child: const Scaffold(
                body: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Center(child: card),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    for (
      var i = 0;
      i < 20 && find.byType(DiscoverTeamCardWidget).evaluate().isEmpty;
      i++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pumpAndSettle();

    expect(find.byType(DiscoverTeamCardWidget), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
