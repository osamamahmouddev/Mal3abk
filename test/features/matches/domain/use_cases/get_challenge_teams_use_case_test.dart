import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/network/api_result.dart';
import 'package:mal3abk/core/network/app_api_failure.dart';
import 'package:mal3abk/features/matches/domain/use_cases/get_challenge_teams_use_case.dart';
import 'package:mal3abk/features/teams/data/models/team_profile_model.dart';
import 'package:mal3abk/features/teams/domain/repos/teams_repo.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/teams_fixtures.dart';

class MockTeamsRepo extends Mock implements TeamsRepo {}

void main() {
  late MockTeamsRepo teamsRepo;
  late GetChallengeTeamsUseCase useCase;

  setUp(() {
    teamsRepo = MockTeamsRepo();
    useCase = GetChallengeTeamsUseCase(teamsRepo: teamsRepo);
  });

  test('loads both public team profiles for the challenge matchup', () async {
    final challenger = teamProfile();
    const challenged = TeamProfileModel(
      id: 'team-2',
      name: 'فريق الصقور',
      city: 'القاهرة',
      governorate: 'القاهرة',
      captainId: 'captain-2',
      isPublic: true,
      isRecruiting: true,
      isOpenForChallenges: true,
      canBeChallenged: true,
      isCallerMember: false,
      stats: teamStats,
    );
    when(
      () => teamsRepo.getTeamProfile('team-1'),
    ).thenAnswer((_) async => ApiResult.success(challenger));
    when(
      () => teamsRepo.getTeamProfile('team-2'),
    ).thenAnswer((_) async => const ApiResult.success(challenged));

    final result = await useCase(
      challengerTeamId: 'team-1',
      challengedTeamId: 'team-2',
    );

    expect(result, isA<Success>());
    final teams = (result as Success).data;
    expect(teams.challenger.name, challenger.name);
    expect(teams.challenged.name, challenged.name);
    verify(() => teamsRepo.getTeamProfile('team-1')).called(1);
    verify(() => teamsRepo.getTeamProfile('team-2')).called(1);
  });

  test('returns the profile error if either team cannot be loaded', () async {
    when(
      () => teamsRepo.getTeamProfile('team-1'),
    ).thenAnswer((_) async => ApiResult.success(teamProfile()));
    when(() => teamsRepo.getTeamProfile('team-2')).thenAnswer(
      (_) async =>
          const ApiResult.failure(AppApiFailure(message: 'errors.network')),
    );

    final result = await useCase(
      challengerTeamId: 'team-1',
      challengedTeamId: 'team-2',
    );

    expect(result, isA<ApiFailure>());
    expect((result as ApiFailure).failure.message, 'errors.network');
  });
}
