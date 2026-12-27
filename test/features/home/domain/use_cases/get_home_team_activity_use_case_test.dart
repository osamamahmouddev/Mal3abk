import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/network/api_result.dart';
import 'package:mal3abk/features/home/domain/use_cases/get_home_team_activity_use_case.dart';
import 'package:mal3abk/features/internal_games/data/models/internal_game_model.dart';
import 'package:mal3abk/features/internal_games/data/models/internal_game_page_model.dart';
import 'package:mal3abk/features/internal_games/data/models/internal_game_participant_model.dart';
import 'package:mal3abk/features/internal_games/domain/repos/internal_games_repo.dart';
import 'package:mal3abk/features/matches/data/models/match_model.dart';
import 'package:mal3abk/features/matches/domain/repos/matches_repo.dart';
import 'package:mal3abk/features/teams/domain/repos/teams_repo.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/matches_fixtures.dart';
import '../../../../helpers/teams_fixtures.dart';

class MockTeamsRepo extends Mock implements TeamsRepo {}

class MockMatchesRepo extends Mock implements MatchesRepo {}

class MockInternalGamesRepo extends Mock implements InternalGamesRepo {}

void main() {
  late MockTeamsRepo teamsRepo;
  late MockMatchesRepo matchesRepo;
  late MockInternalGamesRepo internalGamesRepo;
  late GetHomeTeamActivityUseCase useCase;

  setUp(() {
    teamsRepo = MockTeamsRepo();
    matchesRepo = MockMatchesRepo();
    internalGamesRepo = MockInternalGamesRepo();
    useCase = GetHomeTeamActivityUseCase(
      teamsRepo: teamsRepo,
      matchesRepo: matchesRepo,
      internalGamesRepo: internalGamesRepo,
      clock: () => testNow,
    );
  });

  test('reports that the player has no team', () async {
    when(
      () => teamsRepo.getMyTeams(),
    ).thenAnswer((_) async => const ApiResult.success([]));

    final result = await useCase();

    expect((result as Success).data.hasTeams, isFalse);
    verifyNever(
      () => matchesRepo.getUpcomingMatches(teamId: any(named: 'teamId')),
    );
    verifyNever(() => internalGamesRepo.list(any(), any()));
  });

  test(
    'surfaces the challenge, the unreported match and the next one',
    () async {
      final played = testMatch(
        id: 'played',
        startUtc: testNow.subtract(const Duration(hours: 3)),
        bookingId: 'booking-1',
      );
      final next = testMatch(id: 'next');
      when(
        () => teamsRepo.getMyTeams(),
      ).thenAnswer((_) async => const ApiResult.success([myTeam]));
      when(
        () => matchesRepo.getUpcomingMatches(teamId: testTeamId),
      ).thenAnswer((_) async => ApiResult.success(pageOf([next, played])));
      when(() => matchesRepo.getTeamChallenges(testTeamId)).thenAnswer(
        (_) async => ApiResult.success([
          testChallenge(id: 'theirs', isMyTurn: false),
          testChallenge(id: 'mine'),
        ]),
      );
      when(() => internalGamesRepo.list(testTeamId, 1)).thenAnswer(
        (_) async => ApiResult.success(
          InternalGamePageModel(
            items: [
              InternalGameModel(
                id: 'internal-game-1',
                teamId: testTeamId,
                title: 'ودية الخميس',
                startsAtUtc: testNow.add(const Duration(days: 1)),
                responseDeadlineUtc: testNow.add(const Duration(hours: 20)),
                durationMinutes: 90,
                playersPerSide: 5,
                status: 1,
                version: 1,
                participants: const [
                  InternalGameParticipantModel(
                    playerId: 'me',
                    isMe: true,
                    attendance: 1,
                  ),
                ],
              ),
            ],
          ),
        ),
      );

      final activity = (await useCase() as Success).data;

      expect(activity.challengeAwaitingReply?.id, 'mine');
      expect(activity.matchAwaitingResult?.match.id, 'played');
      expect((activity.nextMatch as MatchModel).id, 'next');
      expect(activity.nextInternalGame?.id, 'internal-game-1');
      expect(activity.internalGamePlayersNeeded, 9);
    },
  );
}
