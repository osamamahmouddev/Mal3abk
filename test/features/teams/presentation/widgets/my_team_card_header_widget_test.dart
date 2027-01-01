import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/config/env_config.dart';
import 'package:mal3abk/core/di/service_locator.dart';
import 'package:mal3abk/features/teams/data/models/team_summary_model.dart';
import 'package:mal3abk/features/teams/presentation/widgets/my_team_card_header_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  setUp(() async {
    await sl.reset();
    sl.registerSingleton<EnvConfig>(const _FakeEnvConfig());
  });

  tearDown(() async {
    await sl.reset();
  });

  testWidgets('resolves a relative team logo against the API host', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    const team = TeamSummaryModel(
      id: 'team-1',
      name: 'Al Najm',
      logoUrl: '/api/v1/media/01a2d1eb-32e1-73a1-bdbb-f808ad2922f2/medium',
      city: 'Cairo',
      governorate: 'Cairo',
      captainId: 'captain-1',
      memberCount: 5,
      rating: 1200,
      matchesPlayed: 0,
      isRecruiting: false,
      isOpenForChallenges: false,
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
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            home: const Scaffold(body: MyTeamCardHeaderWidget(team: team)),
          ),
        ),
      ),
    );
    for (
      var attempt = 0;
      attempt < 20 && find.byType(MyTeamCardHeaderWidget).evaluate().isEmpty;
      attempt++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }

    final image = tester.widget<CachedNetworkImage>(
      find.byType(CachedNetworkImage),
    );
    expect(
      image.imageUrl,
      'https://api.malabak.app/api/v1/media/01a2d1eb-32e1-73a1-bdbb-f808ad2922f2/medium',
    );
    expect(tester.takeException(), isNull);
  });
}
