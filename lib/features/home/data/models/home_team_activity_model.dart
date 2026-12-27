import '../../../matches/data/models/match_details_model.dart';
import '../../../matches/data/models/match_model.dart';
import '../../../matches/data/models/team_challenge_model.dart';
import '../../../internal_games/data/models/internal_game_model.dart';

/// What needs the player's attention across their teams, most urgent first.
class HomeTeamActivityModel {
  const HomeTeamActivityModel({
    required this.hasTeams,
    this.firstTeamId,
    this.challengeAwaitingReply,
    this.matchAwaitingResult,
    this.nextMatch,
    this.nextInternalGame,
    this.internalGamePlayersNeeded,
  });

  final bool hasTeams;
  final String? firstTeamId;
  final TeamChallengeModel? challengeAwaitingReply;
  final MatchDetailsModel? matchAwaitingResult;
  final MatchModel? nextMatch;
  final InternalGameModel? nextInternalGame;
  final int? internalGamePlayersNeeded;

  bool get isQuiet =>
      challengeAwaitingReply == null &&
      matchAwaitingResult == null &&
      nextMatch == null &&
      nextInternalGame == null;
}
