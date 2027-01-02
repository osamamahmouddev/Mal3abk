import '../../data/models/team_story_model.dart';

class TeamStoriesRouteArgs {
  const TeamStoriesRouteArgs({
    required this.stories,
    required this.initialIndex,
    required this.manageableTeamId,
  });

  final List<TeamStoryModel> stories;
  final int initialIndex;
  final String? manageableTeamId;
}
