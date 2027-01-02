import '../../../../core/network/api_result.dart';
import '../../data/models/squad_promo_status_model.dart';
import '../repos/squad_promo_repo.dart';

class GetSquadPromoStatusUseCase {
  GetSquadPromoStatusUseCase({required this.squadPromoRepo});

  final SquadPromoRepo squadPromoRepo;

  Future<ApiResult<SquadPromoStatusModel>> call(String teamId) =>
      squadPromoRepo.getStatus(teamId);
}
