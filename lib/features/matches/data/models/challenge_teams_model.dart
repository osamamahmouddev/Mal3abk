import '../../../teams/data/models/team_profile_model.dart';

class ChallengeTeamsModel {
  const ChallengeTeamsModel({
    required this.challenger,
    required this.challenged,
  });

  final TeamProfileModel challenger;
  final TeamProfileModel challenged;
}
