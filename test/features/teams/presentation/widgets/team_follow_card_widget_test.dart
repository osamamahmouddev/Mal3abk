import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/features/teams/data/models/team_profile_model.dart';
import 'package:mal3abk/features/teams/data/models/team_stats_model.dart';
import 'package:mal3abk/features/teams/domain/repos/teams_repo.dart';
import 'package:mal3abk/features/teams/domain/use_cases/create_team_story_use_case.dart';
import 'package:mal3abk/features/teams/presentation/cubit/my_teams_cubit.dart';
import 'package:mal3abk/features/teams/presentation/cubit/team_social_cubit.dart';
import 'package:mal3abk/features/teams/presentation/widgets/team_follow_card_widget.dart';
import 'package:mocktail/mocktail.dart';

class _MockTeamsRepo extends Mock implements TeamsRepo {}

TeamProfileModel _profile({bool isFollowingCallerTeams = false}) =>
    TeamProfileModel(
      id: 'team-1',
      name: 'فريق النجوم',
      city: 'القاهرة',
      governorate: 'القاهرة',
      captainId: 'captain-1',
      isPublic: true,
      isRecruiting: true,
      isOpenForChallenges: true,
      canBeChallenged: true,
      isCallerMember: false,
      followerTeamCount: 28,
      isFollowingCallerTeams: isFollowingCallerTeams,
      stats: const TeamStatsModel(
        matchesPlayed: 0,
        wins: 0,
        draws: 0,
        losses: 0,
        goalsFor: 0,
        goalsAgainst: 0,
        goalDifference: 0,
        winPercentage: 0,
        rating: 0,
        rank: 0,
      ),
    );

void main() {
  testWidgets(
    'keeps follow action and social counts readable on a narrow screen',
    (tester) async {
      tester.view.physicalSize = const Size(320, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final repo = _MockTeamsRepo();
      final socialCubit = TeamSocialCubit(
        teamsRepo: repo,
        createTeamStoryUseCase: CreateTeamStoryUseCase(teamsRepo: repo),
      );
      final myTeamsCubit = MyTeamsCubit(teamsRepo: repo);
      addTearDown(socialCubit.close);
      addTearDown(myTeamsCubit.close);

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
                body: MultiBlocProvider(
                  providers: [
                    BlocProvider.value(value: socialCubit),
                    BlocProvider.value(value: myTeamsCubit),
                  ],
                  child: TeamFollowCardWidget(profile: _profile()),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 250)),
      );
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text('تابع الفريق'), findsOneWidget);
      expect(find.text('راسل الفريق'), findsOneWidget);
      expect('teams.profile.message_team'.tr(), 'راسل الفريق');
      expect(find.text('المتابعون'), findsOneWidget);
      expect(find.text('يتابع'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('labels a reciprocal follow as follow back', (tester) async {
    final repo = _MockTeamsRepo();
    final socialCubit = TeamSocialCubit(
      teamsRepo: repo,
      createTeamStoryUseCase: CreateTeamStoryUseCase(teamsRepo: repo),
    );
    final myTeamsCubit = MyTeamsCubit(teamsRepo: repo);
    addTearDown(socialCubit.close);
    addTearDown(myTeamsCubit.close);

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
            home: Scaffold(
              body: MultiBlocProvider(
                providers: [
                  BlocProvider.value(value: socialCubit),
                  BlocProvider.value(value: myTeamsCubit),
                ],
                child: TeamFollowCardWidget(
                  profile: _profile(isFollowingCallerTeams: true),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 250)),
    );
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.text('Follow back'), findsOneWidget);
    expect(find.text('Message'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
