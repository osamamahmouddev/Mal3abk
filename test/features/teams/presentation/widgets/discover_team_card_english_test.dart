import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:mal3abk/core/config/env_config.dart';
import 'package:mal3abk/core/di/service_locator.dart';
import 'package:mal3abk/features/teams/data/models/team_discovery_model.dart';
import 'package:mal3abk/features/teams/presentation/widgets/discover_team_card_widget.dart';
import 'package:mal3abk/features/reference/domain/repos/reference_repo.dart';
import 'package:mal3abk/features/reference/presentation/cubit/governorates_cubit.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockReferenceRepo extends Mock implements ReferenceRepo {}

class _FakeEnvConfig implements EnvConfig {
  const _FakeEnvConfig();

  @override
  String get baseUrl => 'https://api.malabak.app';
  @override
  String get envName => 'test';
  @override
  bool get isDebug => true;
  @override
  String get turnstileToken => '';
  @override
  bool get useFirebasePhoneAuth => false;
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('English team card wraps recent form on a narrow screen', (
    tester,
  ) async {
    await sl.reset();
    sl.registerSingleton<EnvConfig>(const _FakeEnvConfig());
    addTearDown(sl.reset);
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    const card = DiscoverTeamCardWidget(
      team: TeamDiscoveryModel(
        id: 'team-1',
        name: 'Long English Football Team Name',
        logoUrl: '/api/v1/media/team-logo/medium',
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
      hasActiveStory: true,
      storyPreviewUrl: 'https://cdn.mal3abk.app/team-stories/story.webp',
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
    expect(find.byTooltip('Team has an active story'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is CachedNetworkImage &&
            widget.imageUrl ==
                'https://cdn.mal3abk.app/team-stories/story.webp',
      ),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is CachedNetworkImage &&
            widget.imageUrl ==
                'https://api.malabak.app/api/v1/media/team-logo/medium',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
