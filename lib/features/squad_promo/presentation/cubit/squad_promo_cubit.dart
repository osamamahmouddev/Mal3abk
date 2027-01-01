import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_result.dart';
import '../../../../core/utils/safe_emit_cubit_mixin.dart';
import '../../../teams/domain/repos/teams_repo.dart';
import '../../domain/use_cases/create_squad_promo_invite_use_case.dart';
import '../../domain/use_cases/get_squad_promo_status_use_case.dart';
import 'squad_promo_state.dart';

class SquadPromoCubit extends Cubit<SquadPromoState>
    with SafeEmitCubitMixin<SquadPromoState> {
  SquadPromoCubit({
    required this.teamsRepo,
    required this.getSquadPromoStatusUseCase,
    required this.createSquadPromoInviteUseCase,
  }) : super(const SquadPromoState.initial());

  final TeamsRepo teamsRepo;
  final GetSquadPromoStatusUseCase getSquadPromoStatusUseCase;
  final CreateSquadPromoInviteUseCase createSquadPromoInviteUseCase;

  /// Bumped per status request; only the latest answer is kept.
  int _statusRequest = 0;

  Future<void> load() async {
    emitIfOpen(const SquadPromoState.loading());
    await refresh();
  }

  /// Reloads the teams and the squad's progress, keeping the chosen team and
  /// its link on screen.
  Future<void> refresh() async {
    final result = await teamsRepo.getMyTeams();
    final current = state;
    final shown = current is SquadPromoTeamsLoaded ? current : null;
    await result.when(
      success: (teams) async {
        if (shown != null && teams.any((t) => t.id == shown.selectedTeamId)) {
          emitIfOpen(shown.copyWith(teams: teams, message: null));
          await _loadStatus(shown.selectedTeamId!);
          return;
        }
        if (teams.isEmpty) {
          emitIfOpen(const SquadPromoState.teamsLoaded(teams: []));
          return;
        }
        final selectedTeamId = teams.first.id;
        emitIfOpen(
          SquadPromoState.teamsLoaded(
            teams: teams,
            selectedTeamId: selectedTeamId,
          ),
        );
        await _loadStatus(selectedTeamId);
      },
      failure: (failure) async => emitIfOpen(
        shown?.copyWith(message: failure.message) ??
            SquadPromoState.error(failure.message),
      ),
    );
  }

  Future<void> selectTeam(String teamId) async {
    final current = state;
    if (current is! SquadPromoTeamsLoaded) return;
    emitIfOpen(
      SquadPromoState.teamsLoaded(teams: current.teams, selectedTeamId: teamId),
    );
    await _loadStatus(teamId);
  }

  Future<void> _loadStatus(String teamId) async {
    final request = ++_statusRequest;
    final result = await getSquadPromoStatusUseCase(teamId);
    final current = state;
    if (current is! SquadPromoTeamsLoaded || request != _statusRequest) return;
    result.when(
      success: (status) =>
          emitIfOpen(current.copyWith(status: status, message: null)),
      failure: (failure) =>
          emitIfOpen(current.copyWith(message: failure.message)),
    );
  }

  Future<void> createInvite() async {
    final current = state;
    if (current is! SquadPromoTeamsLoaded || current.isCreatingInvite) return;
    final teamId = current.selectedTeamId;
    if (teamId == null || current.status?.featureEnabled != true) return;
    emitIfOpen(current.copyWith(isCreatingInvite: true, message: null));

    final result = await createSquadPromoInviteUseCase(teamId);
    final latest = state;
    // Another team was chosen meanwhile: its card starts without a link.
    if (latest is! SquadPromoTeamsLoaded || latest.selectedTeamId != teamId) {
      return;
    }
    result.when(
      success: (invite) =>
          emitIfOpen(latest.copyWith(invite: invite, isCreatingInvite: false)),
      failure: (failure) => emitIfOpen(
        latest.copyWith(message: failure.message, isCreatingInvite: false),
      ),
    );
  }
}
