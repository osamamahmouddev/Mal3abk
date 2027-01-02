import '../../../../core/network/api_failure_mapper.dart';
import '../../../../core/network/api_result.dart';
import '../../domain/repos/squad_promo_repo.dart';
import '../apis/squad_promo_api_service.dart';
import '../models/squad_promo_invite_model.dart';
import '../models/squad_promo_status_model.dart';

class SquadPromoRepoImpl implements SquadPromoRepo {
  SquadPromoRepoImpl({required this.api});

  final SquadPromoApiService api;

  @override
  Future<ApiResult<SquadPromoStatusModel>> getStatus(String teamId) async {
    try {
      return ApiResult.success(await api.getStatus(teamId));
    } catch (error, stackTrace) {
      return ApiResult.failure(ApiFailureMapper.map(error, stackTrace));
    }
  }

  @override
  Future<ApiResult<SquadPromoInviteModel>> createInvite(String teamId) async {
    try {
      return ApiResult.success(await api.createInvite(teamId));
    } catch (error, stackTrace) {
      return ApiResult.failure(ApiFailureMapper.map(error, stackTrace));
    }
  }
}
