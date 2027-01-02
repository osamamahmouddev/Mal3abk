import '../../../../core/network/api_result.dart';
import '../../data/models/internal_game_preferences_model.dart';

abstract class InternalGamePreferencesRepo {
  Future<ApiResult<InternalGamePreferencesModel>> load();
  Future<ApiResult<InternalGamePreferencesModel>> save(
    InternalGamePreferencesModel preferences,
  );
}
