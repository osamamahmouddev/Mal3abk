import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/features/teams/data/models/team_followed_model.dart';
import 'package:mal3abk/features/teams/data/models/team_following_page_model.dart';
import 'package:mal3abk/features/teams/data/models/team_stories_page_model.dart';
import 'package:mal3abk/features/teams/data/models/team_story_model.dart';
import 'package:mal3abk/features/teams/presentation/cubit/team_social_state.dart';

void main() {
  test('story page parses active story timestamps and team details', () {
    final page = TeamStoriesPageModel.fromJson({
      'items': [
        {
          'id': 'story-1',
          'teamId': 'team-1',
          'teamName': 'Falcons',
          'teamLogoUrl': null,
          'mediaId': 'media-1',
          'mediaUrl': '/api/v1/media/media-1/variants/original',
          'createdAtUtc': '2027-01-01T10:00:00Z',
          'expiresAtUtc': '2027-01-02T10:00:00Z',
        },
      ],
      'totalCount': 1,
      'page': 1,
      'pageSize': 50,
    });

    expect(page.items.single, isA<TeamStoryModel>());
    expect(
      page.items.single.expiresAtUtc.difference(page.items.single.createdAtUtc),
      const Duration(hours: 24),
    );
  });

  test('followed-team page exposes head-to-head count', () {
    final page = TeamFollowingPageModel.fromJson({
      'items': [
        {
          'id': 'team-2',
          'name': 'Falcons',
          'logoUrl': null,
          'city': 'Cairo',
          'matchesAgainst': 3,
        },
      ],
      'totalCount': 1,
      'page': 1,
      'pageSize': 20,
    });

    expect(page.items.single, isA<TeamFollowedModel>());
    expect(page.items.single.matchesAgainst, 3);
  });

  test('social state clears nullable errors and tracks busy targets', () {
    const state = TeamSocialState(errorMessage: 'failed');

    final next = state.copyWith(
      errorMessage: null,
      busyFollowTargets: const {'team-2'},
    );

    expect(next.errorMessage, isNull);
    expect(next.busyFollowTargets, contains('team-2'));
  });
}
