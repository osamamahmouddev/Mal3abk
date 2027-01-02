import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/network/api_failure_mapper.dart';
import '../../../../core/network/api_result.dart';
import '../../domain/repos/internal_game_preferences_repo.dart';
import '../models/internal_game_preferences_model.dart';

class SharedPreferencesInternalGamePreferencesRepoImpl
    implements InternalGamePreferencesRepo {
  SharedPreferencesInternalGamePreferencesRepoImpl({required this.preferences});

  final SharedPreferencesAsync preferences;
  static const _locationKey = 'internal_games.last_location';
  static const _pinnedStartMinuteKey = 'internal_games.pinned_start_minute';

  @override
  Future<ApiResult<InternalGamePreferencesModel>> load() async {
    try {
      return ApiResult.success(
        InternalGamePreferencesModel(
          lastLocation: await preferences.getString(_locationKey),
          pinnedStartMinute: await preferences.getInt(_pinnedStartMinuteKey),
        ),
      );
    } catch (error, stackTrace) {
      return ApiResult.failure(ApiFailureMapper.map(error, stackTrace));
    }
  }

  @override
  Future<ApiResult<InternalGamePreferencesModel>> save(
    InternalGamePreferencesModel model,
  ) async {
    try {
      final location = model.lastLocation?.trim() ?? '';
      if (location.isEmpty) {
        await preferences.remove(_locationKey);
      } else {
        await preferences.setString(_locationKey, location);
      }
      if (model.pinnedStartMinute == null) {
        await preferences.remove(_pinnedStartMinuteKey);
      } else {
        await preferences.setInt(
          _pinnedStartMinuteKey,
          model.pinnedStartMinute!,
        );
      }
      return ApiResult.success(model);
    } catch (error, stackTrace) {
      return ApiResult.failure(ApiFailureMapper.map(error, stackTrace));
    }
  }
}
