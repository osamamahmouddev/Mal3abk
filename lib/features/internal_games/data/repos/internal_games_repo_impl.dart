import '../../../../core/network/api_result.dart';
import '../../../../core/network/api_failure_mapper.dart';
import '../../domain/repos/internal_games_repo.dart';
import '../apis/internal_games_api_service.dart';
import '../models/internal_game_model.dart';
import '../models/internal_game_invite_request_body.dart';
import '../models/internal_game_invite_result_model.dart';
import '../models/internal_game_page_model.dart';
import '../models/internal_game_request_body.dart';

class InternalGamesRepoImpl implements InternalGamesRepo {
  InternalGamesRepoImpl({required this.api});
  final InternalGamesApiService api;

  @override
  Future<ApiResult<InternalGamePageModel>> list(String teamId, int page) async {
    try {
      return ApiResult.success(await api.list(teamId, page));
    } catch (e, st) {
      return ApiResult.failure(ApiFailureMapper.map(e, st));
    }
  }

  @override
  Future<ApiResult<InternalGameModel>> get(String id) async {
    try {
      return ApiResult.success(await api.get(id));
    } catch (e, st) {
      return ApiResult.failure(ApiFailureMapper.map(e, st));
    }
  }

  @override
  Future<ApiResult<InternalGameModel>> create(
    String teamId,
    InternalGameRequestBody body,
  ) async {
    try {
      return ApiResult.success(await api.create(teamId, body));
    } catch (e, st) {
      return ApiResult.failure(ApiFailureMapper.map(e, st));
    }
  }

  @override
  Future<ApiResult<InternalGameModel>> update(
    String id,
    InternalGameRequestBody body,
  ) async {
    try {
      return ApiResult.success(await api.update(id, body));
    } catch (e, st) {
      return ApiResult.failure(ApiFailureMapper.map(e, st));
    }
  }

  @override
  Future<ApiResult<InternalGameModel>> respond(
    String id,
    Map<String, dynamic> body,
  ) async {
    try {
      return ApiResult.success(await api.respond(id, body));
    } catch (e, st) {
      return ApiResult.failure(ApiFailureMapper.map(e, st));
    }
  }

  @override
  Future<ApiResult<InternalGameInviteResultModel>> invite(
    String id,
    InternalGameInviteRequestBody body,
  ) async {
    try {
      return ApiResult.success(await api.invite(id, body));
    } catch (e, st) {
      return ApiResult.failure(ApiFailureMapper.map(e, st));
    }
  }

  @override
  Future<ApiResult<InternalGameModel>> squads(
    String id,
    Map<String, dynamic> body,
  ) async {
    try {
      return ApiResult.success(await api.squads(id, body));
    } catch (e, st) {
      return ApiResult.failure(ApiFailureMapper.map(e, st));
    }
  }

  @override
  Future<ApiResult<InternalGameModel>> finalize(
    String id,
    Map<String, dynamic> body,
  ) async {
    try {
      return ApiResult.success(await api.finalize(id, body));
    } catch (e, st) {
      return ApiResult.failure(ApiFailureMapper.map(e, st));
    }
  }

  @override
  Future<ApiResult<InternalGameModel>> cancel(
    String id,
    Map<String, dynamic> body,
  ) async {
    try {
      return ApiResult.success(await api.cancel(id, body));
    } catch (e, st) {
      return ApiResult.failure(ApiFailureMapper.map(e, st));
    }
  }
}
