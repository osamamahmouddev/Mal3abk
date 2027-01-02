import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/safe_emit_cubit_mixin.dart';
import '../../../../core/network/api_result.dart';
import '../../data/models/internal_game_model.dart';
import '../../data/models/internal_game_invite_request_body.dart';
import '../../domain/repos/internal_games_repo.dart';
import '../../domain/use_cases/assign_internal_game_player_use_case.dart';
import 'internal_game_details_state.dart';

class InternalGameDetailsCubit extends Cubit<InternalGameDetailsState>
    with SafeEmitCubitMixin<InternalGameDetailsState> {
  InternalGameDetailsCubit({required this.repo, required this.assign})
    : super(const InternalGameDetailsState.initial());
  final InternalGamesRepo repo;
  final AssignInternalGamePlayerUseCase assign;
  Future<void> load(String id) async {
    if (state case InternalGameDetailsSuccess(busy: true)) return;
    emitIfOpen(const InternalGameDetailsState.loading());
    final result = await repo.get(id);
    if (isClosed) return;
    result.when(
      success: (g) => emitIfOpen(InternalGameDetailsState.success(g)),
      failure: (f) => emitIfOpen(InternalGameDetailsState.error(f.message)),
    );
  }

  Future<void> respond(int status) => perform(
    (g) => repo.respond(g.id, {'version': g.version, 'status': status}),
  );
  Future<void> assignPlayer(String playerId, int? side) =>
      perform((g) => assign(game: g, playerId: playerId, side: side));
  Future<void> assignPosition(String playerId, int side, int positionIndex) =>
      perform(
        (g) => assign(
          game: g,
          playerId: playerId,
          side: side,
          positionIndex: positionIndex,
        ),
      );
  Future<int?> invitePlayers(List<String> playerIds) async {
    final game = switch (state) {
      InternalGameDetailsSuccess(:final game, busy: false) => game,
      _ => null,
    };
    if (game == null || playerIds.isEmpty) return null;
    emitIfOpen(InternalGameDetailsState.success(game, busy: true));
    final result = await repo.invite(
      game.id,
      InternalGameInviteRequestBody(
        version: game.version,
        playerIds: playerIds,
      ),
    );
    if (isClosed) return null;
    switch (result) {
      case Success(:final data):
        emitIfOpen(InternalGameDetailsState.success(game));
        return data.invitedCount;
      case ApiFailure(:final failure):
        emitIfOpen(
          InternalGameDetailsState.success(game, message: failure.message),
        );
        return null;
    }
    return null;
  }

  Future<void> finalize() =>
      perform((g) => repo.finalize(g.id, {'version': g.version}));
  Future<void> cancel(String reason) => perform(
    (g) => repo.cancel(g.id, {'version': g.version, 'reason': reason}),
  );

  Future<void> perform(
    Future<ApiResult<InternalGameModel>> Function(InternalGameModel) action,
  ) async {
    final game = switch (state) {
      InternalGameDetailsSuccess(:final game, busy: false) => game,
      _ => null,
    };
    if (game == null) return;
    emitIfOpen(InternalGameDetailsState.success(game, busy: true));
    final result = await action(game);
    if (isClosed) return;
    switch (result) {
      case Success(:final data):
        emitIfOpen(InternalGameDetailsState.success(data));
      case ApiFailure(:final failure):
        if (failure.statusCode == 409) {
          final fresh = await repo.get(game.id);
          if (isClosed) return;
          fresh.when(
            success: (g) => emitIfOpen(
              InternalGameDetailsState.success(g, message: failure.message),
            ),
            failure: (_) =>
                emitIfOpen(InternalGameDetailsState.error(failure.message)),
          );
        } else {
          emitIfOpen(
            InternalGameDetailsState.success(game, message: failure.message),
          );
        }
    }
  }
}
