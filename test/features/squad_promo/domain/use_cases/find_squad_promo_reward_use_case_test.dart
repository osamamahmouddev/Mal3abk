import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/network/api_result.dart';
import 'package:mal3abk/core/network/app_api_failure.dart';
import 'package:mal3abk/features/squad_promo/data/models/squad_promo_status_model.dart';
import 'package:mal3abk/features/squad_promo/domain/repos/squad_promo_repo.dart';
import 'package:mal3abk/features/squad_promo/domain/use_cases/find_squad_promo_reward_use_case.dart';
import 'package:mal3abk/features/teams/data/models/team_summary_model.dart';
import 'package:mal3abk/features/teams/domain/repos/teams_repo.dart';
import 'package:mocktail/mocktail.dart';

class _MockTeamsRepo extends Mock implements TeamsRepo {}

class _MockSquadPromoRepo extends Mock implements SquadPromoRepo {}

void main() {
  late _MockTeamsRepo teamsRepo;
  late _MockSquadPromoRepo promoRepo;
  late FindSquadPromoRewardUseCase find;
  const failure = AppApiFailure(message: 'errors.network');

  TeamSummaryModel team(String id) => TeamSummaryModel(
    id: id,
    name: 'Team $id',
    city: 'Cairo',
    governorate: 'Cairo',
    captainId: 'p1',
    memberCount: 5,
    rating: 0,
    matchesPlayed: 0,
    isRecruiting: false,
    isOpenForChallenges: false,
  );

  SquadPromoStatusModel status({required bool canRedeem}) =>
      SquadPromoStatusModel(
        status: canRedeem ? 'available' : 'in_progress',
        reasonCode: '',
        featureEnabled: true,
        isQualified: canRedeem,
        canRedeem: canRedeem,
        activeTeamMembers: 5,
        requiredTeamMembers: 5,
        attributedActiveMembers: 4,
        requiredAttributedMembers: 4,
        discountPercent: 15,
      );

  setUp(() {
    teamsRepo = _MockTeamsRepo();
    promoRepo = _MockSquadPromoRepo();
    find = FindSquadPromoRewardUseCase(
      teamsRepo: teamsRepo,
      squadPromoRepo: promoRepo,
    );
  });

  test('finds the team whose discount is ready', () async {
    when(
      () => teamsRepo.getMyTeams(),
    ).thenAnswer((_) async => ApiResult.success([team('a'), team('b')]));
    when(
      () => promoRepo.getStatus('a'),
    ).thenAnswer((_) async => const ApiResult.failure(failure));
    when(
      () => promoRepo.getStatus('b'),
    ).thenAnswer((_) async => ApiResult.success(status(canRedeem: true)));

    final reward = await find();

    expect(reward?.teamId, 'b');
    expect(reward?.teamName, 'Team b');
    expect(reward?.discountPercent, 15);
  });

  test('finds nothing without a ready discount or a team list', () async {
    when(
      () => teamsRepo.getMyTeams(),
    ).thenAnswer((_) async => ApiResult.success([team('a')]));
    when(
      () => promoRepo.getStatus('a'),
    ).thenAnswer((_) async => ApiResult.success(status(canRedeem: false)));
    expect(await find(), isNull);

    when(
      () => teamsRepo.getMyTeams(),
    ).thenAnswer((_) async => const ApiResult.failure(failure));
    expect(await find(), isNull);
  });
}
