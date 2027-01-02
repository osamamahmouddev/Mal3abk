import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/network/api_result.dart';
import 'package:mal3abk/features/teams/data/models/team_stories_page_model.dart';
import 'package:mal3abk/features/teams/data/models/team_summary_model.dart';
import 'package:mal3abk/features/teams/domain/repos/teams_repo.dart';
import 'package:mal3abk/features/teams/domain/use_cases/create_team_story_use_case.dart';
import 'package:mal3abk/features/teams/presentation/cubit/my_teams_cubit.dart';
import 'package:mal3abk/features/teams/presentation/cubit/my_teams_state.dart';
import 'package:mal3abk/features/teams/presentation/cubit/team_social_cubit.dart';
import 'package:mal3abk/features/teams/presentation/widgets/team_stories_feed_widget.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/pump_localized.dart';

class _MockTeamsRepo extends Mock implements TeamsRepo {}

TeamSummaryModel _team(String id, String name) => TeamSummaryModel(
  id: id,
  name: name,
  city: 'Cairo',
  governorate: 'Cairo',
  captainId: 'captain-$id',
  memberCount: 5,
  rating: 1500,
  matchesPlayed: 2,
  isRecruiting: true,
  isOpenForChallenges: true,
  myRole: 1,
  isPublic: true,
);

void main() {
  testWidgets(
    'offers a team picker before posting when multiple teams qualify',
    (tester) async {
      final repo = _MockTeamsRepo();
      when(() => repo.getMyTeams()).thenAnswer(
        (_) async =>
            ApiResult.success([_team('t1', 'Falcons'), _team('t2', 'Stars')]),
      );
      when(() => repo.getActiveTeamStories()).thenAnswer(
        (_) async => const ApiResult.success(
          TeamStoriesPageModel(items: [], totalCount: 0, page: 1, pageSize: 50),
        ),
      );

      final myTeamsCubit = MyTeamsCubit(teamsRepo: repo);
      final socialCubit = TeamSocialCubit(
        teamsRepo: repo,
        createTeamStoryUseCase: CreateTeamStoryUseCase(teamsRepo: repo),
      );
      addTearDown(myTeamsCubit.close);
      addTearDown(socialCubit.close);
      await myTeamsCubit.load();
      await socialCubit.loadStories();
      expect(myTeamsCubit.state, isA<MyTeamsSuccess>());
      expect((myTeamsCubit.state as MyTeamsSuccess).teams, hasLength(2));

      await pumpLocalized(
        tester,
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: myTeamsCubit),
            BlocProvider.value(value: socialCubit),
          ],
          child: const TeamStoriesFeedWidget(),
        ),
      );

      expect(find.text('حالات الفرق'), findsOneWidget);
      expect(find.text('أضف ستوري'), findsOneWidget);
      expect(find.byIcon(Icons.add_rounded), findsOneWidget);
      await tester.tap(find.byIcon(Icons.add_rounded));
      await tester.pumpAndSettle();

      expect(find.text('هتنزل الحالة باسم أنهي فريق؟'), findsOneWidget);
      expect(find.text('Falcons'), findsOneWidget);
      expect(find.text('Stars'), findsOneWidget);
    },
  );

  testWidgets(
    'does not offer story publishing to members without a leader role',
    (tester) async {
      final repo = _MockTeamsRepo();
      when(() => repo.getActiveTeamStories()).thenAnswer(
        (_) async => const ApiResult.success(
          TeamStoriesPageModel(items: [], totalCount: 0, page: 1, pageSize: 50),
        ),
      );
      when(() => repo.getMyTeams()).thenAnswer(
        (_) async => const ApiResult.success([
          TeamSummaryModel(
            id: 't1',
            name: 'Falcons',
            city: 'Cairo',
            governorate: 'Cairo',
            captainId: 'captain-t1',
            memberCount: 5,
            rating: 1500,
            matchesPlayed: 2,
            isRecruiting: true,
            isOpenForChallenges: true,
            myRole: 3,
            isPublic: true,
          ),
        ]),
      );

      final myTeamsCubit = MyTeamsCubit(teamsRepo: repo);
      final socialCubit = TeamSocialCubit(
        teamsRepo: repo,
        createTeamStoryUseCase: CreateTeamStoryUseCase(teamsRepo: repo),
      );
      addTearDown(myTeamsCubit.close);
      addTearDown(socialCubit.close);
      await myTeamsCubit.load();
      await socialCubit.loadStories();
      await pumpLocalized(
        tester,
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: myTeamsCubit),
            BlocProvider.value(value: socialCubit),
          ],
          child: const TeamStoriesFeedWidget(),
        ),
      );

      expect(find.text('أضف ستوري'), findsNothing);
    },
  );
}
