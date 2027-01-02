import '../../../../core/network/api_result.dart';
import '../../../../core/network/app_api_failure.dart';
import '../../data/models/internal_game_model.dart';
import '../../data/models/internal_game_request_body.dart';
import '../../data/models/internal_game_preferences_model.dart';
import '../repos/internal_game_preferences_repo.dart';
import '../repos/internal_games_repo.dart';

class SaveInternalGameUseCase {
  SaveInternalGameUseCase({required this.repo, this.preferencesRepo});
  final InternalGamesRepo repo;
  final InternalGamePreferencesRepo? preferencesRepo;
  Future<ApiResult<InternalGameModel>> call({
    required String teamId,
    required String title,
    required String location,
    required DateTime? start,
    required DateTime? deadline,
    required int duration,
    required int size,
    InternalGameModel? original,
    bool pinStartTime = false,
    DateTime? now,
  }) async {
    final currentTime = now ?? DateTime.now().toUtc();
    if (title.trim().isEmpty ||
        title.trim().length > 100 ||
        location.length > 250 ||
        start == null ||
        deadline == null ||
        !start.isAfter(currentTime) ||
        !deadline.isAfter(currentTime) ||
        deadline.isAfter(start) ||
        duration < 30 ||
        duration > 240 ||
        ![5, 7, 11].contains(size)) {
      return const ApiResult.failure(
        AppApiFailure(message: 'internal_games.invalid_form'),
      );
    }
    final body = InternalGameRequestBody(
      title: title.trim(),
      location: location.trim().isEmpty ? null : location.trim(),
      startsAtUtc: start.toUtc(),
      responseDeadlineUtc: deadline.toUtc(),
      durationMinutes: duration,
      playersPerSide: size,
      version: original?.version,
    );
    final result = original == null
        ? repo.create(teamId, body)
        : repo.update(original.id, body);
    final saved = await result;
    if (saved case Success(:final data)) {
      await preferencesRepo?.save(
        InternalGamePreferencesModel(
          lastLocation: location.trim(),
          pinnedStartMinute: pinStartTime
              ? start.hour * 60 + start.minute
              : null,
        ),
      );
      return ApiResult.success(data);
    }
    return saved;
  }
}
