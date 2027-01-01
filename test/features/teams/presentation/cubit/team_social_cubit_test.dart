import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/network/api_result.dart';
import 'package:mal3abk/features/teams/data/models/team_following_page_model.dart';
import 'package:mal3abk/features/teams/data/models/team_followed_model.dart';
import 'package:mal3abk/features/teams/data/models/team_stories_page_model.dart';
import 'package:mal3abk/features/teams/domain/repos/teams_repo.dart';
import 'package:mal3abk/features/teams/domain/use_cases/create_team_story_use_case.dart';
import 'package:mal3abk/features/teams/presentation/cubit/team_social_cubit.dart';
import 'package:mocktail/mocktail.dart';

class _MockTeamsRepo extends Mock implements TeamsRepo {}

void main() {
  late _MockTeamsRepo repo;
  late TeamSocialCubit cubit;

  setUp(() {
    repo = _MockTeamsRepo();
    cubit = TeamSocialCubit(
      teamsRepo: repo,
      createTeamStoryUseCase: CreateTeamStoryUseCase(teamsRepo: repo),
    );
  });

  tearDown(() => cubit.close());

  test('follow applies to player teams and clears target busy state', () async {
    when(
      () => repo.followTeam('target'),
    ).thenAnswer((_) async => const ApiResult<void>.success(null));
    when(() => repo.getFollowedTeams()).thenAnswer(
      (_) async => const ApiResult.success(
        TeamFollowingPageModel(items: [], totalCount: 0, page: 1, pageSize: 20),
      ),
    );

    final result = await cubit.followTeam('target');

    expect(result, isTrue);
    expect(cubit.state.busyFollowTargets, isEmpty);
    expect(cubit.state.successMessage, 'teams.profile.follow_success');
    verify(() => repo.followTeam('target')).called(1);
  });

  test('story feed updates without touching follow state', () async {
    when(() => repo.getActiveTeamStories()).thenAnswer(
      (_) async => const ApiResult.success(
        TeamStoriesPageModel(items: [], totalCount: 0, page: 1, pageSize: 50),
      ),
    );

    await cubit.loadStories();

    expect(cubit.state.isLoadingStories, isFalse);
    expect(cubit.state.stories, isEmpty);
  });

  test('follower list is loaded for the selected team', () async {
    when(() => repo.getTeamFollowers('target')).thenAnswer(
      (_) async => const ApiResult.success(
        TeamFollowingPageModel(
          items: [
            TeamFollowedModel(
              id: 'follower',
              name: 'Falcons',
              city: 'Cairo',
              matchesAgainst: 2,
            ),
          ],
          totalCount: 1,
          page: 1,
          pageSize: 20,
        ),
      ),
    );

    final followers = await cubit.loadTeamFollowers('target');

    expect(followers, hasLength(1));
    expect(followers.single.name, 'Falcons');
  });
}
