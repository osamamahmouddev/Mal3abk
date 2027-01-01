import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/squad_promo_invite_model.dart';
import '../models/squad_promo_status_model.dart';

part 'squad_promo_api_service.g.dart';

@RestApi()
abstract class SquadPromoApiService {
  factory SquadPromoApiService(Dio dio, {String? baseUrl}) =
      _SquadPromoApiService;

  @GET('/api/v1/teams/{teamId}/squad-promo/status')
  Future<SquadPromoStatusModel> getStatus(@Path('teamId') String teamId);

  @POST('/api/v1/teams/{teamId}/squad-promo/invite')
  Future<SquadPromoInviteModel> createInvite(@Path('teamId') String teamId);
}
