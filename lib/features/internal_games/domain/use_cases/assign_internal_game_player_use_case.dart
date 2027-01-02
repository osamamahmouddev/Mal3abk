import '../../../../core/network/api_result.dart';
import '../../../../core/network/app_api_failure.dart';
import '../../data/models/internal_game_model.dart';
import '../repos/internal_games_repo.dart';

class AssignInternalGamePlayerUseCase {
  AssignInternalGamePlayerUseCase({required this.repo});
  final InternalGamesRepo repo;
  Future<ApiResult<InternalGameModel>> call({
    required InternalGameModel game,
    required String playerId,
    required int? side,
    int? positionIndex,
  }) {
    final valid = game.participants.any(
      (p) => p.playerId == playerId && p.attendance == 1,
    );
    if (!valid ||
        (side != null && ![1, 2, 3].contains(side)) ||
        (side == 3 && positionIndex != null) ||
        (positionIndex != null && positionIndex < 0)) {
      return Future.value(
        const ApiResult.failure(
          AppApiFailure(message: 'internal_games.invalid_assignment'),
        ),
      );
    }
    final source = game.participants.firstWhere((p) => p.playerId == playerId);
    final occupant = game.participants.where(
      (p) =>
          p.playerId != playerId &&
          p.side == side &&
          p.positionIndex == positionIndex &&
          positionIndex != null,
    );
    final swappedPlayerId = occupant.isEmpty ? null : occupant.first.playerId;
    final assignments = <Map<String, dynamic>>[];
    for (final participant in game.participants) {
      if (participant.playerId == playerId) {
        continue;
      }
      if (participant.playerId == swappedPlayerId) {
        final returnToBench =
            source.side == null || source.positionIndex == null;
        assignments.add({
          'playerId': participant.playerId,
          'side': returnToBench ? 3 : source.side,
          if (!returnToBench) 'positionIndex': source.positionIndex,
        });
        continue;
      }
      if (participant.side != null) {
        assignments.add({
          'playerId': participant.playerId,
          'side': participant.side,
          if (participant.positionIndex case final int index)
            'positionIndex': index,
        });
      }
    }
    if (side != null) {
      assignments.add({
        'playerId': playerId,
        'side': side,
        if (positionIndex case final int index) 'positionIndex': index,
      });
    }
    return repo.squads(game.id, {
      'version': game.version,
      'assignments': assignments,
    });
  }
}
