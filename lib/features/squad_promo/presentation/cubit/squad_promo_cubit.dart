import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_result.dart';
import '../../../../core/utils/safe_emit_cubit_mixin.dart';
import '../../../teams/data/models/team_summary_model.dart';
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
  int _selectionRequest = 0;

  Future<void> load() async {
    emitIfOpen(const SquadPromoState.loading());
    final result = await teamsRepo.getMyTeams();
    String? firstTeamId;
    result.when(
      success: (teams) {
        if (teams.isEmpty) {
          emitIfOpen(const SquadPromoState.teamsLoaded(teams: []));
          return;
        }
        emitIfOpen(
          SquadPromoState.teamsLoaded(
            teams: teams,
            selectedTeamId: teams.first.id,
          ),
        );
        firstTeamId = teams.first.id;
      },
      failure: (failure) => emitIfOpen(SquadPromoState.error(failure.message)),
    );
    if (firstTeamId != null) await selectTeam(firstTeamId!);
  }

  Future<void> selectTeam(String teamId) async {
    final request = ++_selectionRequest;
    final current = switch (state) {
      SquadPromoTeamsLoaded(:final teams) => teams,
      _ => <TeamSummaryModel>[],
    };
    if (current.isEmpty) return;
    emitIfOpen(
      SquadPromoState.teamsLoaded(teams: current, selectedTeamId: teamId),
    );
    final result = await getSquadPromoStatusUseCase(teamId);
    if (isClosed || request != _selectionRequest) return;
    result.when(
      success: (status) => emitIfOpen(
        SquadPromoState.teamsLoaded(
          teams: current,
          selectedTeamId: teamId,
          status: status,
        ),
      ),
      failure: (failure) => emitIfOpen(
        SquadPromoState.teamsLoaded(
          teams: current,
          selectedTeamId: teamId,
          message: failure.message,
        ),
      ),
    );
  }

  Future<void> createInvite() async {
    final current = switch (state) {
      SquadPromoTeamsLoaded(
        :final teams,
        :final selectedTeamId,
        :final status,
      ) =>
        (teams: teams, teamId: selectedTeamId, status: status),
      _ => (teams: <TeamSummaryModel>[], teamId: null, status: null),
    };
    if (current.teamId == null || current.status?.featureEnabled != true) {
      return;
    }
    final requestedTeamId = current.teamId!;
    final result = await createSquadPromoInviteUseCase(requestedTeamId);
    final latestTeamId = switch (state) {
      SquadPromoTeamsLoaded(:final selectedTeamId) => selectedTeamId,
      _ => null,
    };
    if (latestTeamId != requestedTeamId) return;
    result.when(
      success: (invite) => emitIfOpen(
        SquadPromoState.teamsLoaded(
          teams: current.teams,
          selectedTeamId: current.teamId,
          status: current.status,
          invite: invite,
        ),
      ),
      failure: (failure) => emitIfOpen(
        SquadPromoState.teamsLoaded(
          teams: current.teams,
          selectedTeamId: current.teamId,
          status: current.status,
          message: failure.message,
        ),
      ),
    );
  }

  void clearMessage() {
    final current = switch (state) {
      SquadPromoTeamsLoaded(
        :final teams,
        :final selectedTeamId,
        :final status,
        :final invite,
      ) =>
        (teams: teams, teamId: selectedTeamId, status: status, invite: invite),
      _ => null,
    };
    if (current != null) {
      emitIfOpen(
        SquadPromoState.teamsLoaded(
          teams: current.teams,
          selectedTeamId: current.teamId,
          status: current.status,
          invite: current.invite,
        ),
      );
    }
  }
}
