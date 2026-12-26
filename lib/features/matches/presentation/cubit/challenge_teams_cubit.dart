import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_result.dart';
import '../../../../core/utils/safe_emit_cubit_mixin.dart';
import '../../domain/use_cases/get_challenge_teams_use_case.dart';
import 'challenge_teams_state.dart';

class ChallengeTeamsCubit extends Cubit<ChallengeTeamsState>
    with SafeEmitCubitMixin<ChallengeTeamsState> {
  ChallengeTeamsCubit({required this.getChallengeTeamsUseCase})
    : super(const ChallengeTeamsInitial());

  final GetChallengeTeamsUseCase getChallengeTeamsUseCase;

  Future<void> load({
    required String challengerTeamId,
    required String challengedTeamId,
  }) async {
    emitIfOpen(const ChallengeTeamsLoading());
    final result = await getChallengeTeamsUseCase(
      challengerTeamId: challengerTeamId,
      challengedTeamId: challengedTeamId,
    );
    result.when(
      success: (teams) => emitIfOpen(ChallengeTeamsSuccess(teams)),
      failure: (failure) => emitIfOpen(ChallengeTeamsError(failure.message)),
    );
  }
}
