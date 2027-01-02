import '../../../../core/network/api_result.dart';
import '../../data/models/internal_game_model.dart';
import '../../data/models/internal_game_page_model.dart';
import '../../data/models/internal_game_request_body.dart';
import '../../data/models/internal_game_invite_request_body.dart';
import '../../data/models/internal_game_invite_result_model.dart';

abstract class InternalGamesRepo {
  Future<ApiResult<InternalGamePageModel>> list(String teamId, int page);
  Future<ApiResult<InternalGameModel>> get(String id);
  Future<ApiResult<InternalGameModel>> create(
    String teamId,
    InternalGameRequestBody body,
  );
  Future<ApiResult<InternalGameModel>> update(
    String id,
    InternalGameRequestBody body,
  );
  Future<ApiResult<InternalGameModel>> respond(
    String id,
    Map<String, dynamic> body,
  );
  Future<ApiResult<InternalGameInviteResultModel>> invite(
    String id,
    InternalGameInviteRequestBody body,
  );
  Future<ApiResult<InternalGameModel>> squads(
    String id,
    Map<String, dynamic> body,
  );
  Future<ApiResult<InternalGameModel>> finalize(
    String id,
    Map<String, dynamic> body,
  );
  Future<ApiResult<InternalGameModel>> cancel(
    String id,
    Map<String, dynamic> body,
  );
}
