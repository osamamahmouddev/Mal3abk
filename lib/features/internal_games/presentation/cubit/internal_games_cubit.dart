import '../../../../core/network/api_result.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/safe_emit_cubit_mixin.dart';
import '../../domain/repos/internal_games_repo.dart';
import 'internal_games_state.dart';

class InternalGamesCubit extends Cubit<InternalGamesState>
    with SafeEmitCubitMixin<InternalGamesState> {
  InternalGamesCubit({required this.repo})
    : super(const InternalGamesState.initial());
  final InternalGamesRepo repo;
  int request = 0;
  Future<void> load(String teamId, {int page = 1}) async {
    final current = ++request;
    emitIfOpen(const InternalGamesState.loading());
    final result = await repo.list(teamId, page);
    if (isClosed || current != request) return;
    result.when(
      success: (data) => emitIfOpen(InternalGamesState.success(data)),
      failure: (f) => emitIfOpen(InternalGamesState.error(f.message)),
    );
  }
}
