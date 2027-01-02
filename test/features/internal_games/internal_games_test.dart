import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mal3abk/core/network/api_result.dart';
import 'package:mal3abk/core/network/app_api_failure.dart';
import 'package:mal3abk/core/routes/deep_link_resolver.dart';
import 'package:mal3abk/core/routes/routes.dart';
import 'package:mal3abk/features/internal_games/data/apis/internal_games_api_service.dart';
import 'package:mal3abk/features/internal_games/data/models/internal_game_model.dart';
import 'package:mal3abk/features/internal_games/data/models/internal_game_page_model.dart';
import 'package:mal3abk/features/internal_games/data/models/internal_game_request_body.dart';
import 'package:mal3abk/features/internal_games/data/repos/internal_games_repo_impl.dart';
import 'package:mal3abk/features/internal_games/domain/repos/internal_games_repo.dart';
import 'package:mal3abk/features/internal_games/domain/use_cases/assign_internal_game_player_use_case.dart';
import 'package:mal3abk/features/internal_games/domain/use_cases/save_internal_game_use_case.dart';
import 'package:mal3abk/features/internal_games/presentation/cubit/internal_game_details_cubit.dart';
import 'package:mal3abk/features/internal_games/presentation/cubit/internal_game_details_state.dart';
import 'package:mal3abk/features/internal_games/presentation/cubit/internal_game_form_cubit.dart';
import 'package:mal3abk/features/internal_games/presentation/cubit/internal_game_form_state.dart';
import 'package:mal3abk/features/internal_games/presentation/cubit/internal_games_cubit.dart';
import 'package:mal3abk/features/internal_games/presentation/cubit/internal_games_state.dart';
import '../../helpers/fake_http_adapter.dart';

class MockInternalGamesRepo extends Mock implements InternalGamesRepo {}

class MockInternalGamesApi extends Mock implements InternalGamesApiService {}

Map<String, dynamic> gameJson({int version = 1}) => {
  'id': 'game-1',
  'teamId': 'team-1',
  'title': 'Training',
  'startsAtUtc': '2027-01-02T18:00:00Z',
  'responseDeadlineUtc': '2027-01-02T17:00:00Z',
  'durationMinutes': 60,
  'playersPerSide': 5,
  'status': 1,
  'version': version,
  'canManage': true,
  'canRespond': true,
  'canFinalize': false,
  'participants': [
    {'playerId': 'p1', 'playerName': 'One', 'attendance': 1, 'side': 1},
    {'playerId': 'p2', 'playerName': 'Two', 'attendance': 1, 'side': 2},
    {'playerId': 'p3', 'playerName': 'Three', 'attendance': null, 'side': null},
  ],
};

void main() {
  late MockInternalGamesRepo repo;
  setUpAll(
    () => registerFallbackValue(
      InternalGameRequestBody(
        title: 'Training',
        startsAtUtc: DateTime.utc(2027),
        responseDeadlineUtc: DateTime.utc(2027),
        durationMinutes: 60,
        playersPerSide: 5,
      ),
    ),
  );
  setUp(() => repo = MockInternalGamesRepo());

  test('notification deep link opens internal game details', () {
    final target = DeepLinkResolver.resolve('malabak://internal-game/game-1');
    expect(target?.route, AppRoutes.internalGameDetails);
    expect(target?.arguments, 'game-1');
    expect(
      DeepLinkResolver.resolve('malabak://internal-game/game-1/extra'),
      isNull,
    );
  });

  test(
    'retrofit list and RSVP use versioned paths and serializable bodies',
    () async {
      final adapter = FakeHttpAdapter(
        (request) => FakeHttpAdapter.json(
          200,
          request.method == 'GET'
              ? {
                  'items': [gameJson()],
                  'totalCount': 1,
                  'page': 1,
                  'pageSize': 20,
                }
              : gameJson(version: 2),
        ),
      );
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
        ..httpClientAdapter = adapter;
      final actual = InternalGamesRepoImpl(api: InternalGamesApiService(dio));
      final list = await actual.list('team-1', 2);
      expect(list, isA<Success<InternalGamePageModel>>());
      expect(
        adapter.requests.first.path,
        '/api/v1/teams/team-1/internal-games',
      );
      expect(adapter.requests.first.queryParameters['page'], 2);
      await actual.respond('game-1', {'version': 1, 'status': 1});
      expect(
        adapter.requests.last.path,
        '/api/v1/internal-games/game-1/attendance/me',
      );
      expect(adapter.requests.last.data, {'version': 1, 'status': 1});
      dio.close();
    },
  );

  test('repository maps API conflicts to a localized failure', () async {
    final adapter = FakeHttpAdapter(
      (_) => FakeHttpAdapter.json(409, {'code': 'InternalGame.Stale'}),
    );
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
      ..httpClientAdapter = adapter;
    final result = await InternalGamesRepoImpl(
      api: InternalGamesApiService(dio),
    ).get('game-1');
    expect(result, isA<ApiFailure<InternalGameModel>>());
    final failure = (result as ApiFailure<InternalGameModel>).failure;
    expect(failure.statusCode, 409);
    expect(failure.message, 'internal_games.stale');
    dio.close();
  });

  test('save use case rejects missing dates without calling the API', () async {
    final result = await SaveInternalGameUseCase(repo: repo)(
      teamId: 'team-1',
      title: '',
      location: '',
      start: null,
      deadline: null,
      duration: 60,
      size: 5,
    );
    expect(result, isA<ApiFailure<InternalGameModel>>());
    verifyNever(() => repo.create(any(), any()));
  });

  test(
    'save use case validates deadline and preserves optimistic version on edit',
    () async {
      final game = InternalGameModel.fromJson(gameJson());
      when(
        () => repo.update('game-1', any()),
      ).thenAnswer((_) async => ApiResult.success(game));
      final save = SaveInternalGameUseCase(repo: repo);
      final invalid = await save(
        teamId: 'team-1',
        title: 'Training',
        location: '',
        start: game.startsAtUtc,
        deadline: game.startsAtUtc.add(const Duration(hours: 1)),
        duration: 60,
        size: 5,
        now: DateTime.utc(2026),
      );
      expect(invalid, isA<ApiFailure<InternalGameModel>>());
      await save(
        teamId: 'team-1',
        title: ' Training ',
        location: '',
        start: game.startsAtUtc,
        deadline: game.responseDeadlineUtc,
        duration: 60,
        size: 5,
        original: game,
        now: DateTime.utc(2026),
      );
      final body =
          verify(() => repo.update('game-1', captureAny())).captured.single
              as InternalGameRequestBody;
      expect(body.version, 1);
      expect(body.title, 'Training');
      expect(body.location, isNull);
    },
  );

  test(
    'assignment preserves other players and never duplicates the moved player',
    () async {
      final game = InternalGameModel.fromJson(gameJson());
      when(
        () => repo.squads('game-1', any()),
      ).thenAnswer((_) async => ApiResult.success(game));
      await AssignInternalGamePlayerUseCase(repo: repo)(
        game: game,
        playerId: 'p1',
        side: 3,
      );
      final body =
          verify(() => repo.squads('game-1', captureAny())).captured.single
              as Map<String, dynamic>;
      expect(body['version'], 1);
      expect(body['assignments'], [
        {'playerId': 'p2', 'side': 2},
        {'playerId': 'p1', 'side': 3},
      ]);
    },
  );

  test(
    'position assignment swaps the player already in the target slot',
    () async {
      final game = InternalGameModel.fromJson({
        ...gameJson(),
        'participants': [
          {
            'playerId': 'p1',
            'playerName': 'One',
            'attendance': 1,
            'side': 1,
            'positionIndex': 0,
          },
          {
            'playerId': 'p2',
            'playerName': 'Two',
            'attendance': 1,
            'side': 2,
            'positionIndex': 1,
          },
        ],
      });
      when(
        () => repo.squads('game-1', any()),
      ).thenAnswer((_) async => ApiResult.success(game));

      await AssignInternalGamePlayerUseCase(repo: repo)(
        game: game,
        playerId: 'p1',
        side: 2,
        positionIndex: 1,
      );

      final body =
          verify(() => repo.squads('game-1', captureAny())).captured.single
              as Map<String, dynamic>;
      expect(body['assignments'], [
        {'playerId': 'p2', 'side': 1, 'positionIndex': 0},
        {'playerId': 'p1', 'side': 2, 'positionIndex': 1},
      ]);
    },
  );

  test('assignment rejects unconfirmed players', () async {
    final result = await AssignInternalGamePlayerUseCase(repo: repo)(
      game: InternalGameModel.fromJson(gameJson()),
      playerId: 'p3',
      side: 1,
    );
    expect(result, isA<ApiFailure<InternalGameModel>>());
    verifyNever(() => repo.squads(any(), any()));
  });

  test('list cubit emits loading and error and can retry', () async {
    when(() => repo.list('team-1', 1)).thenAnswer(
      (_) async => const ApiResult.failure(AppApiFailure(message: 'offline')),
    );
    final cubit = InternalGamesCubit(repo: repo);
    final states = expectLater(
      cubit.stream,
      emitsInOrder([
        isA<InternalGamesLoading>(),
        isA<InternalGamesError>(),
        isA<InternalGamesLoading>(),
        isA<InternalGamesSuccess>(),
      ]),
    );
    await cubit.load('team-1');
    expect(cubit.state, isA<InternalGamesError>());
    when(
      () => repo.list('team-1', 1),
    ).thenAnswer((_) async => const ApiResult.success(InternalGamePageModel()));
    await cubit.load('team-1');
    expect(cubit.state, isA<InternalGamesSuccess>());
    await states;
    await cubit.close();
  });

  test(
    'list cubit ignores an older response arriving after a newer page',
    () async {
      final slow = Completer<ApiResult<InternalGamePageModel>>();
      when(() => repo.list('team-1', 1)).thenAnswer((_) => slow.future);
      when(() => repo.list('team-1', 2)).thenAnswer(
        (_) async => const ApiResult.success(InternalGamePageModel(page: 2)),
      );
      final cubit = InternalGamesCubit(repo: repo);
      final first = cubit.load('team-1');
      await cubit.load('team-1', page: 2);
      slow.complete(const ApiResult.success(InternalGamePageModel(page: 1)));
      await first;
      expect((cubit.state as InternalGamesSuccess).data.page, 2);
      await cubit.close();
    },
  );

  test(
    'details cubit refreshes after conflict and keeps the failure visible',
    () async {
      final game = InternalGameModel.fromJson(gameJson());
      final fresh = InternalGameModel.fromJson(gameJson(version: 3));
      when(
        () => repo.get('game-1'),
      ).thenAnswer((_) async => ApiResult.success(game));
      when(() => repo.respond('game-1', any())).thenAnswer(
        (_) async => const ApiResult.failure(
          AppApiFailure(message: 'internal_games.stale', statusCode: 409),
        ),
      );
      final cubit = InternalGameDetailsCubit(
        repo: repo,
        assign: AssignInternalGamePlayerUseCase(repo: repo),
      );
      await cubit.load('game-1');
      when(
        () => repo.get('game-1'),
      ).thenAnswer((_) async => ApiResult.success(fresh));
      await cubit.respond(1);
      final state = cubit.state as InternalGameDetailsSuccess;
      expect(state.game.version, 3);
      expect(state.message, 'internal_games.stale');
      expect(state.busy, false);
      await cubit.close();
    },
  );

  test('form cubit emits validation errors', () async {
    final cubit = InternalGameFormCubit(
      save: SaveInternalGameUseCase(repo: repo),
    );
    await cubit.submit(
      teamId: 'team-1',
      title: '',
      location: '',
      start: null,
      deadline: null,
      duration: 60,
      size: 5,
    );
    expect(cubit.state, isA<InternalGameFormError>());
    await cubit.close();
  });
}
