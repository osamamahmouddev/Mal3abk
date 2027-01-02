import '../../../../core/network/api_result.dart';
import '../../data/models/squad_promo_invite_model.dart';
import '../repos/squad_promo_repo.dart';

class CreateSquadPromoInviteUseCase {
  CreateSquadPromoInviteUseCase({required this.squadPromoRepo});

  final SquadPromoRepo squadPromoRepo;

  Future<ApiResult<SquadPromoInviteModel>> call(String teamId) =>
      squadPromoRepo.createInvite(teamId);
}
