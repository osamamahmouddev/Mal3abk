import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/network/api_result.dart';
import 'package:mal3abk/features/squad_promo/domain/use_cases/create_squad_promo_invite_use_case.dart';
import 'package:mal3abk/features/squad_promo/domain/use_cases/get_squad_promo_status_use_case.dart';
import 'package:mal3abk/features/squad_promo/presentation/cubit/squad_promo_cubit.dart';
import 'package:mal3abk/features/squad_promo/presentation/cubit/squad_promo_state.dart';
import 'package:mal3abk/features/squad_promo/presentation/screens/squad_promo_screen.dart';
import 'package:mal3abk/features/teams/domain/repos/teams_repo.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockTeamsRepo extends Mock implements TeamsRepo {}

class _MockGetStatus extends Mock implements GetSquadPromoStatusUseCase {}

class _MockCreateInvite extends Mock implements CreateSquadPromoInviteUseCase {}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  for (final locale in const [Locale('en'), Locale('ar')]) {
    testWidgets(
      'shows the localized empty state on a narrow screen ($locale)',
      (tester) async {
        tester.view.physicalSize = const Size(320, 700);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        final teamsRepo = _MockTeamsRepo();
        when(
          () => teamsRepo.getMyTeams(),
        ).thenAnswer((_) async => const ApiResult.success([]));
        final cubit = SquadPromoCubit(
          teamsRepo: teamsRepo,
          getSquadPromoStatusUseCase: _MockGetStatus(),
          createSquadPromoInviteUseCase: _MockCreateInvite(),
        );
        addTearDown(cubit.close);

        await tester.pumpWidget(
          EasyLocalization(
            supportedLocales: const [Locale('en'), Locale('ar')],
            path: 'assets/translations',
            fallbackLocale: const Locale('en'),
            startLocale: locale,
            useOnlyLangCode: true,
            child: ScreenUtilPlusInit(
              designSize: const Size(390, 844),
              builder: (context, _) => MaterialApp(
                locale: context.locale,
                supportedLocales: context.supportedLocales,
                localizationsDelegates: context.localizationDelegates,
                home: BlocProvider.value(
                  value: cubit,
                  child: const SquadPromoScreen(
                    shareBaseUrl: 'https://mal3abk.app',
                  ),
                ),
              ),
            ),
          ),
        );
        await cubit.load();
        expect(cubit.state, const SquadPromoState.teamsLoaded(teams: []));
        for (
          var attempt = 0;
          attempt < 20 && find.byType(SquadPromoScreen).evaluate().isEmpty;
          attempt++
        ) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)),
          );
          await tester.pump(const Duration(milliseconds: 50));
        }
        await tester.pumpAndSettle();

        expect(find.byType(SquadPromoScreen), findsOneWidget);
        expect(find.byType(Scaffold), findsOneWidget);
        expect(
          tester
              .widget<Directionality>(find.byType(Directionality).first)
              .textDirection
              .toString(),
          locale.languageCode == 'ar'
              ? 'TextDirection.rtl'
              : 'TextDirection.ltr',
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
}
