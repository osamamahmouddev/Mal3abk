import '../../../../core/network/api_result.dart';
import '../../../teams/data/models/team_summary_model.dart';
import '../../../teams/domain/repos/teams_repo.dart';
import '../../data/models/squad_promo_reward_model.dart';
import '../repos/squad_promo_repo.dart';

/// Finds the first of the player's teams with an unused squad discount.
///
/// The discount is an extra on top of a booking, so a failed answer means "no
/// discount" and never stops the booking. The server checks it again when the
/// booking is priced and made.
class FindSquadPromoRewardUseCase {
  FindSquadPromoRewardUseCase({
    required this.teamsRepo,
    required this.squadPromoRepo,
  });

  final TeamsRepo teamsRepo;
  final SquadPromoRepo squadPromoRepo;

  Future<SquadPromoRewardModel?> call() async {
    final teams = await teamsRepo.getMyTeams();
    if (teams is! Success<List<TeamSummaryModel>>) return null;
    final rewards = await Future.wait(teams.data.map(_rewardOf));
    return rewards.nonNulls.firstOrNull;
  }

  Future<SquadPromoRewardModel?> _rewardOf(TeamSummaryModel team) async {
    final status = await squadPromoRepo.getStatus(team.id);
    return status.when(
      success: (status) => status.canRedeem
          ? SquadPromoRewardModel(
              teamId: team.id,
              teamName: team.name,
              discountPercent: status.discountPercent,
            )
          : null,
      failure: (_) => null,
    );
  }
}
