import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../teams/data/models/team_summary_model.dart';
import '../../data/models/squad_promo_invite_model.dart';
import '../../data/models/squad_promo_status_model.dart';

part 'squad_promo_state.freezed.dart';

@freezed
sealed class SquadPromoState with _$SquadPromoState {
  const factory SquadPromoState.initial() = SquadPromoInitial;
  const factory SquadPromoState.loading() = SquadPromoLoading;
  const factory SquadPromoState.teamsLoaded({
    required List<TeamSummaryModel> teams,
    String? selectedTeamId,
    SquadPromoStatusModel? status,
    SquadPromoInviteModel? invite,
    @Default(false) bool isCreatingInvite,
    String? message,
  }) = SquadPromoTeamsLoaded;
  const factory SquadPromoState.error(String message) = SquadPromoError;
}
