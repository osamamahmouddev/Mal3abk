import '../../data/models/challenge_teams_model.dart';

sealed class ChallengeTeamsState {
  const ChallengeTeamsState();
}

class ChallengeTeamsInitial extends ChallengeTeamsState {
  const ChallengeTeamsInitial();
}

class ChallengeTeamsLoading extends ChallengeTeamsState {
  const ChallengeTeamsLoading();
}

class ChallengeTeamsSuccess extends ChallengeTeamsState {
  const ChallengeTeamsSuccess(this.teams);

  final ChallengeTeamsModel teams;
}

class ChallengeTeamsError extends ChallengeTeamsState {
  const ChallengeTeamsError(this.message);

  final String message;
}
