import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/network/api_result.dart';
import 'package:mal3abk/core/network/app_api_failure.dart';
import 'package:mal3abk/features/teams/data/models/team_story_model.dart';
import 'package:mal3abk/features/teams/domain/repos/teams_repo.dart';
import 'package:mal3abk/features/teams/domain/use_cases/create_team_story_use_case.dart';
import 'package:mocktail/mocktail.dart';

class _MockTeamsRepo extends Mock implements TeamsRepo {}

void main() {
  late _MockTeamsRepo teamsRepo;
  late CreateTeamStoryUseCase useCase;

  final imageBytes = Uint8List.fromList([1, 2, 3]);
  final story = TeamStoryModel(
    id: 'story-1',
    teamId: 'team-1',
    teamName: 'Champions',
    mediaId: 'media-1',
    mediaUrl: '/api/v1/media/media-1/large?exp=123&sig=abc',
    createdAtUtc: DateTime.utc(2027, 1, 1, 10),
    expiresAtUtc: DateTime.utc(2027, 1, 2, 10),
  );

  setUp(() {
    teamsRepo = _MockTeamsRepo();
    useCase = CreateTeamStoryUseCase(teamsRepo: teamsRepo);
  });

  test(
    'recreates an expired upload ticket once then publishes the story',
    () async {
      when(
        () => teamsRepo.createTeamStory('team-1', 'media-1'),
      ).thenAnswer((_) async => ApiResult.success(story));

      final calls = <int>[];
      when(() => teamsRepo.uploadTeamStory(imageBytes)).thenAnswer((_) async {
        calls.add(1);
        if (calls.length == 1) {
          return const ApiResult.failure(
            AppApiFailure(
              message: 'errors.media.upload_expired',
              code: 'Media.UploadExpired',
            ),
          );
        }
        return const ApiResult.success('media-1');
      });

      final result = await useCase(teamId: 'team-1', imageBytes: imageBytes);

      expect(result, isA<Success<TeamStoryModel>>());
      expect((result as Success<TeamStoryModel>).data, same(story));
      expect(calls, hasLength(2));
      verify(() => teamsRepo.createTeamStory('team-1', 'media-1')).called(1);
    },
  );

  test(
    'uploads a fresh image when the server reports that media is not ready',
    () async {
      when(() => teamsRepo.createTeamStory('team-1', 'media-1')).thenAnswer(
        (_) async => const ApiResult.failure(
          AppApiFailure(
            message: 'errors.media.upload_not_ready',
            code: 'Media.UploadNotReady',
          ),
        ),
      );
      when(
        () => teamsRepo.createTeamStory('team-1', 'media-2'),
      ).thenAnswer((_) async => ApiResult.success(story));
      var uploadCount = 0;
      when(() => teamsRepo.uploadTeamStory(imageBytes)).thenAnswer((_) async {
        uploadCount++;
        return ApiResult.success(uploadCount == 1 ? 'media-1' : 'media-2');
      });

      final result = await useCase(teamId: 'team-1', imageBytes: imageBytes);

      expect(result, isA<Success<TeamStoryModel>>());
      expect((result as Success<TeamStoryModel>).data, same(story));
      expect(uploadCount, 2);
      verify(() => teamsRepo.createTeamStory('team-1', 'media-2')).called(1);
    },
  );
}
