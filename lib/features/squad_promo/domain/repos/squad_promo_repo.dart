import '../../../../core/network/api_result.dart';
import '../../data/models/squad_promo_invite_model.dart';
import '../../data/models/squad_promo_status_model.dart';

abstract class SquadPromoRepo {
  Future<ApiResult<SquadPromoStatusModel>> getStatus(String teamId);
  Future<ApiResult<SquadPromoInviteModel>> createInvite(String teamId);
}
