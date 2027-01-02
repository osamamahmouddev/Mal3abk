import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/features/squad_promo/domain/use_cases/create_squad_promo_invite_use_case.dart';
import 'package:mal3abk/features/squad_promo/domain/use_cases/get_squad_promo_status_use_case.dart';
import 'package:mal3abk/features/squad_promo/presentation/cubit/squad_promo_cubit.dart';
import 'package:mal3abk/features/squad_promo/presentation/widgets/squad_promo_team_picker_widget.dart';
import 'package:mal3abk/features/teams/data/models/team_summary_model.dart';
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

  testWidgets('animates a stronger border while the team picker is focused', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final cubit = SquadPromoCubit(
      teamsRepo: _MockTeamsRepo(),
      getSquadPromoStatusUseCase: _MockGetStatus(),
      createSquadPromoInviteUseCase: _MockCreateInvite(),
    );
    addTearDown(cubit.close);

    const team = TeamSummaryModel(
      id: 'team-1',
      name: 'The Stars',
      city: 'Cairo',
      governorate: 'Cairo',
      captainId: 'captain-1',
      memberCount: 5,
      rating: 0,
      matchesPlayed: 0,
      isRecruiting: false,
      isOpenForChallenges: false,
    );
    const alternateTeam = TeamSummaryModel(
      id: 'team-2',
      name: 'The Falcons',
      city: 'Cairo',
      governorate: 'Cairo',
      captainId: 'captain-2',
      memberCount: 5,
      rating: 0,
      matchesPlayed: 0,
      isRecruiting: false,
      isOpenForChallenges: false,
    );

    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('ar')],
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
            theme: ThemeData.dark(),
            home: Scaffold(
              body: BlocProvider.value(
                value: cubit,
                child: const Padding(
                  padding: EdgeInsets.all(16),
                  child: SquadPromoTeamPickerWidget(
                    teams: [team, alternateTeam],
                    selectedTeamId: 'team-1',
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    for (
      var attempt = 0;
      attempt < 20 &&
          find.byType(SquadPromoTeamPickerWidget).evaluate().isEmpty;
      attempt++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(SquadPromoTeamPickerWidget), findsOneWidget);

    final animatedBorderFinder = find.descendant(
      of: find.byType(SquadPromoTeamPickerWidget),
      matching: find.byType(AnimatedContainer),
    );
    expect(animatedBorderFinder, findsOneWidget);

    BoxDecoration decoration() =>
        tester.widget<AnimatedContainer>(animatedBorderFinder).decoration!
            as BoxDecoration;

    expect(decoration().border!.top.width, 1.25);

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(decoration().border!.top.width, 2);
    expect(decoration().boxShadow, isNotEmpty);

    await tester.tap(find.text('The Falcons'));
    await tester.pumpAndSettle();
    expect(decoration().border!.top.width, 1.25);
    expect(tester.takeException(), isNull);
  });
}
