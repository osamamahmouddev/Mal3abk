import '../../../../core/network/api_result.dart';
import '../../../teams/data/models/team_profile_model.dart';
import '../../../teams/domain/repos/teams_repo.dart';
import '../../data/models/challenge_teams_model.dart';

class GetChallengeTeamsUseCase {
  GetChallengeTeamsUseCase({required this.teamsRepo});

  final TeamsRepo teamsRepo;

  Future<ApiResult<ChallengeTeamsModel>> call({
    required String challengerTeamId,
    required String challengedTeamId,
  }) async {
    final profiles = await Future.wait([
      teamsRepo.getTeamProfile(challengerTeamId),
      teamsRepo.getTeamProfile(challengedTeamId),
    ]);

    final challengerResult = profiles[0];
    final challengedResult = profiles[1];

    if (challengerResult case ApiFailure<TeamProfileModel>(:final failure)) {
      return ApiResult.failure(failure);
    }
    if (challengedResult case ApiFailure<TeamProfileModel>(:final failure)) {
      return ApiResult.failure(failure);
    }

    return ApiResult.success(
      ChallengeTeamsModel(
        challenger: (challengerResult as Success<TeamProfileModel>).data,
        challenged: (challengedResult as Success<TeamProfileModel>).data,
      ),
    );
  }
}
