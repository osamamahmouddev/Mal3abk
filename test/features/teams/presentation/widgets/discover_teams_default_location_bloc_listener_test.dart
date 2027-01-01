import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/network/api_result.dart';
import 'package:mal3abk/features/teams/data/models/team_discovery_filters.dart';
import 'package:mal3abk/features/teams/data/models/team_discovery_page_model.dart';
import 'package:mal3abk/features/teams/data/models/team_summary_model.dart';
import 'package:mal3abk/features/teams/domain/repos/teams_repo.dart';
import 'package:mal3abk/features/teams/presentation/cubit/discover_teams_cubit.dart';
import 'package:mal3abk/features/teams/presentation/cubit/my_teams_cubit.dart';
import 'package:mal3abk/features/teams/presentation/widgets/discover_teams_default_location_bloc_listener.dart';
import 'package:mocktail/mocktail.dart';

class _MockTeamsRepo extends Mock implements TeamsRepo {}

void main() {
  setUpAll(() => registerFallbackValue(const TeamDiscoveryFilters()));

  testWidgets('loads discovery using the first team district by default', (
    tester,
  ) async {
    final repo = _MockTeamsRepo();
    when(() => repo.getMyTeams()).thenAnswer(
      (_) async => ApiResult.success([
        _team(district: 'Helwan'),
        _team(district: 'Maadi'),
      ]),
    );
    when(
      () => repo.discoverTeams(
        search: null,
        filters: any(named: 'filters'),
        page: any(named: 'page'),
      ),
    ).thenAnswer(
      (_) async => const ApiResult.success(
        TeamDiscoveryPageModel(totalCount: 0, page: 1, pageSize: 20),
      ),
    );

    final myTeamsCubit = MyTeamsCubit(teamsRepo: repo);
    final discoverTeamsCubit = DiscoverTeamsCubit(teamsRepo: repo);
    addTearDown(myTeamsCubit.close);
    addTearDown(discoverTeamsCubit.close);
    await myTeamsCubit.load();

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: myTeamsCubit),
          BlocProvider.value(value: discoverTeamsCubit),
        ],
        child: const MaterialApp(
          home: DiscoverTeamsDefaultLocationBlocListener(
            child: Scaffold(body: Text('discovery')),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(discoverTeamsCubit.filters.city, 'Cairo');
    expect(discoverTeamsCubit.filters.governorate, 'Cairo');
    expect(discoverTeamsCubit.filters.district, 'Helwan');
    verify(
      () => repo.discoverTeams(
        search: null,
        filters: any(
          named: 'filters',
          that: isA<TeamDiscoveryFilters>().having(
            (filters) => filters.district,
            'district',
            'Helwan',
          ),
        ),
        page: any(named: 'page'),
      ),
    ).called(1);
  });
}

TeamSummaryModel _team({required String district}) => TeamSummaryModel(
  id: 'team-$district',
  name: district,
  city: 'Cairo',
  governorate: 'Cairo',
  district: district,
  captainId: 'captain',
  memberCount: 5,
  rating: 1500,
  matchesPlayed: 0,
  isRecruiting: true,
  isOpenForChallenges: true,
);
