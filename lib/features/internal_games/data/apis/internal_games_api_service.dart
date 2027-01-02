import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../models/internal_game_model.dart';
import '../models/internal_game_invite_request_body.dart';
import '../models/internal_game_invite_result_model.dart';
import '../models/internal_game_page_model.dart';
import '../models/internal_game_request_body.dart';

part 'internal_games_api_service.g.dart';

@RestApi()
abstract class InternalGamesApiService {
  factory InternalGamesApiService(Dio dio, {String? baseUrl}) =
      _InternalGamesApiService;

  @GET('/api/v1/teams/{teamId}/internal-games')
  Future<InternalGamePageModel> list(
    @Path('teamId') String teamId,
    @Query('page') int page,
  );

  @GET('/api/v1/internal-games/{id}')
  Future<InternalGameModel> get(@Path('id') String id);

  @POST('/api/v1/teams/{teamId}/internal-games')
  Future<InternalGameModel> create(
    @Path('teamId') String teamId,
    @Body() InternalGameRequestBody body,
  );

  @PATCH('/api/v1/internal-games/{id}')
  Future<InternalGameModel> update(
    @Path('id') String id,
    @Body() InternalGameRequestBody body,
  );

  @PUT('/api/v1/internal-games/{id}/attendance/me')
  Future<InternalGameModel> respond(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @POST('/api/v1/internal-games/{id}/invite')
  Future<InternalGameInviteResultModel> invite(
    @Path('id') String id,
    @Body() InternalGameInviteRequestBody body,
  );

  @PUT('/api/v1/internal-games/{id}/squads')
  Future<InternalGameModel> squads(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @POST('/api/v1/internal-games/{id}/finalize')
  Future<InternalGameModel> finalize(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @POST('/api/v1/internal-games/{id}/cancel')
  Future<InternalGameModel> cancel(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );
}
