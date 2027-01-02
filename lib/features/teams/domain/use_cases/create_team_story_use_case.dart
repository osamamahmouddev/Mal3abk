import 'dart:typed_data';

import '../../../../core/network/api_result.dart';
import '../../data/models/team_story_model.dart';
import '../repos/teams_repo.dart';

class CreateTeamStoryUseCase {
  CreateTeamStoryUseCase({required this.teamsRepo});

  final TeamsRepo teamsRepo;

  Future<ApiResult<TeamStoryModel>> call({
    required String teamId,
    required Uint8List imageBytes,
  }) async {
    var upload = await teamsRepo.uploadTeamStory(imageBytes);
    if (upload case ApiFailure<String>(
      :final failure,
    ) when failure.code == 'Media.UploadExpired') {
      upload = await teamsRepo.uploadTeamStory(imageBytes);
    }

    return _createFromUpload(teamId, imageBytes, upload);
  }

  Future<ApiResult<TeamStoryModel>> _createFromUpload(
    String teamId,
    Uint8List imageBytes,
    ApiResult<String> upload,
  ) async {
    if (upload case ApiFailure<String>(:final failure)) {
      return ApiResult.failure(failure);
    }

    final Success<String>(data: mediaId) = upload as Success<String>;
    final result = await teamsRepo.createTeamStory(teamId, mediaId);
    if (result case ApiFailure<TeamStoryModel>(
      :final failure,
    ) when failure.code == 'Media.UploadNotReady') {
      final retryUpload = await teamsRepo.uploadTeamStory(imageBytes);
      if (retryUpload case ApiFailure<String>(failure: final retryFailure)) {
        return ApiResult.failure(retryFailure);
      }

      final Success<String>(data: retryMediaId) =
          retryUpload as Success<String>;
      return teamsRepo.createTeamStory(teamId, retryMediaId);
    }

    return result;
  }
}
