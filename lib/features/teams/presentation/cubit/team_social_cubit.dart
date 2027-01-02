import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_result.dart';
import '../../../../core/utils/safe_emit_cubit_mixin.dart';
import '../../data/models/team_followed_model.dart';
import '../../domain/repos/teams_repo.dart';
import '../../domain/use_cases/create_team_story_use_case.dart';
import 'team_social_state.dart';

class TeamSocialCubit extends Cubit<TeamSocialState>
    with SafeEmitCubitMixin<TeamSocialState> {
  TeamSocialCubit({
    required this.teamsRepo,
    required this.createTeamStoryUseCase,
  }) : super(const TeamSocialState());

  final TeamsRepo teamsRepo;
  final CreateTeamStoryUseCase createTeamStoryUseCase;

  Future<void> loadStories() async {
    emitIfOpen(
      state.copyWith(isLoadingStories: true, storiesErrorMessage: null),
    );
    final result = await teamsRepo.getActiveTeamStories();
    result.when(
      success: (page) => emitIfOpen(
        state.copyWith(
          isLoadingStories: false,
          stories: page.items,
          storiesErrorMessage: null,
        ),
      ),
      failure: (failure) => emitIfOpen(
        state.copyWith(
          isLoadingStories: false,
          storiesErrorMessage: failure.message,
        ),
      ),
    );
  }

  Future<List<TeamFollowedModel>> loadFollowedTeams() async {
    final result = await teamsRepo.getFollowedTeams();
    return result.when(
      success: (page) {
        emitIfOpen(
          state.copyWith(
            followedTeams: page.items,
            followedTeamsCount: page.totalCount,
          ),
        );
        return page.items;
      },
      failure: (_) => state.followedTeams,
    );
  }

  Future<List<TeamFollowedModel>> loadTeamFollowers(String teamId) async {
    final result = await teamsRepo.getTeamFollowers(teamId);
    return result.when(
      success: (page) => page.items,
      failure: (_) => const <TeamFollowedModel>[],
    );
  }

  Future<bool> followTeam(String targetTeamId) async {
    emitIfOpen(
      state.copyWith(
        busyFollowTargets: {...state.busyFollowTargets, targetTeamId},
        errorMessage: null,
      ),
    );
    final result = await teamsRepo.followTeam(targetTeamId);
    return result.when(
      success: (_) async {
        await loadFollowedTeams();
        emitIfOpen(
          state.copyWith(
            busyFollowTargets: {...state.busyFollowTargets}
              ..remove(targetTeamId),
            successMessage: 'teams.profile.follow_success',
          ),
        );
        return true;
      },
      failure: (failure) {
        emitIfOpen(
          state.copyWith(
            busyFollowTargets: {...state.busyFollowTargets}
              ..remove(targetTeamId),
            errorMessage: failure.message,
          ),
        );
        return false;
      },
    );
  }

  Future<bool> unfollowTeam(String targetTeamId) async {
    emitIfOpen(
      state.copyWith(
        busyFollowTargets: {...state.busyFollowTargets, targetTeamId},
        errorMessage: null,
      ),
    );
    final result = await teamsRepo.unfollowTeam(targetTeamId);
    return result.when(
      success: (_) async {
        await loadFollowedTeams();
        emitIfOpen(
          state.copyWith(
            busyFollowTargets: {...state.busyFollowTargets}
              ..remove(targetTeamId),
            successMessage: 'teams.profile.unfollow_success',
          ),
        );
        return true;
      },
      failure: (failure) {
        emitIfOpen(
          state.copyWith(
            busyFollowTargets: {...state.busyFollowTargets}
              ..remove(targetTeamId),
            errorMessage: failure.message,
          ),
        );
        return false;
      },
    );
  }

  Future<bool> createStory(String teamId, Uint8List imageBytes) async {
    emitIfOpen(state.copyWith(isSubmittingStory: true, errorMessage: null));
    final result = await createTeamStoryUseCase(
      teamId: teamId,
      imageBytes: imageBytes,
    );
    return result.when(
      success: (_) async {
        emitIfOpen(
          state.copyWith(
            isSubmittingStory: false,
            successMessage: 'teams.profile.story_published',
          ),
        );
        await loadStories();
        return true;
      },
      failure: (failure) {
        emitIfOpen(
          state.copyWith(
            isSubmittingStory: false,
            errorMessage: failure.message,
          ),
        );
        return false;
      },
    );
  }

  Future<bool> removeStory(String teamId, String storyId) async {
    final result = await teamsRepo.removeTeamStory(teamId, storyId);
    return result.when(
      success: (_) async {
        await loadStories();
        return true;
      },
      failure: (failure) async {
        emitIfOpen(state.copyWith(errorMessage: failure.message));
        return false;
      },
    );
  }
}
