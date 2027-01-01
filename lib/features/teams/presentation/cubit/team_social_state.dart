import '../../data/models/team_followed_model.dart';
import '../../data/models/team_story_model.dart';

const _unset = Object();

class TeamSocialState {
  const TeamSocialState({
    this.stories = const [],
    this.isLoadingStories = false,
    this.isSubmittingStory = false,
    this.followedTeams = const [],
    this.followedTeamsCount = 0,
    this.busyFollowTargets = const {},
    this.storiesErrorMessage,
    this.errorMessage,
    this.successMessage,
  });

  final List<TeamStoryModel> stories;
  final bool isLoadingStories;
  final bool isSubmittingStory;
  final List<TeamFollowedModel> followedTeams;
  final int followedTeamsCount;
  final Set<String> busyFollowTargets;
  final String? storiesErrorMessage;
  final String? errorMessage;
  final String? successMessage;

  TeamSocialState copyWith({
    List<TeamStoryModel>? stories,
    bool? isLoadingStories,
    bool? isSubmittingStory,
    List<TeamFollowedModel>? followedTeams,
    int? followedTeamsCount,
    Set<String>? busyFollowTargets,
    Object? storiesErrorMessage = _unset,
    Object? errorMessage = _unset,
    Object? successMessage = _unset,
  }) => TeamSocialState(
    stories: stories ?? this.stories,
    isLoadingStories: isLoadingStories ?? this.isLoadingStories,
    isSubmittingStory: isSubmittingStory ?? this.isSubmittingStory,
    followedTeams: followedTeams ?? this.followedTeams,
    followedTeamsCount: followedTeamsCount ?? this.followedTeamsCount,
    busyFollowTargets: busyFollowTargets ?? this.busyFollowTargets,
    storiesErrorMessage: identical(storiesErrorMessage, _unset)
        ? this.storiesErrorMessage
        : storiesErrorMessage as String?,
    errorMessage: identical(errorMessage, _unset)
        ? this.errorMessage
        : errorMessage as String?,
    successMessage: identical(successMessage, _unset)
        ? this.successMessage
        : successMessage as String?,
  );
}
