import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/offline/network_status.dart';
import 'package:mal3abk/core/offline/offline_cache_interceptor.dart';
import 'package:mal3abk/core/offline/offline_cache_policy.dart';
import 'package:mal3abk/core/offline/offline_cache_store.dart';

import '../../helpers/fake_http_adapter.dart';

void main() {
  late MemoryOfflineCacheStore store;
  late NetworkStatus status;
  late Dio dio;
  late FakeHttpAdapter adapter;
  late bool networkDown;
  late DateTime now;

  setUp(() {
    now = DateTime(2026, 11, 28, 10);
    store = MemoryOfflineCacheStore(now: () => now);
    status = NetworkStatus();
    networkDown = false;
    adapter = FakeHttpAdapter((options) {
      if (networkDown) {
        throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
        );
      }
      if (options.queryParameters['signOutMidway'] == true) {
        // The user signs out while this request is on the way.
        store.clear();
      }
      if (options.path.contains('broken')) {
        return FakeHttpAdapter.json(500, {'title': 'oops'});
      }
      return FakeHttpAdapter.json(200, {
        'path': options.uri.path,
        'call': adapter.requests.length,
      });
    });
    dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..httpClientAdapter = adapter
      ..interceptors.add(
        OfflineCacheInterceptor(store: store, networkStatus: status),
      );
  });

  tearDown(() => status.dispose());

  test('a saved answer is shown when the network fails', () async {
    final fresh = await dio.get<dynamic>('/api/v1/me/bookings/b1');
    networkDown = true;

    final offline = await dio.get<dynamic>('/api/v1/me/bookings/b1');

    expect(offline.data, fresh.data);
    expect(offline.extra[OfflineCacheInterceptor.cachedAtKey], now);
    expect(status.state.value.serverUnreachable, isTrue);
    expect(status.state.value.showingCachedSince, now);
  });

  test('the error still comes when nothing was saved', () async {
    networkDown = true;

    await expectLater(
      dio.get<dynamic>('/api/v1/home'),
      throwsA(
        isA<DioException>().having(
          (e) => e.type,
          'type',
          DioExceptionType.connectionError,
        ),
      ),
    );
    expect(status.state.value.isOffline, isTrue);
    expect(status.state.value.showingCachedSince, isNull);
  });

  test('free slots are never saved, so booking needs the server', () async {
    await dio.get<dynamic>('/api/v1/venues/v1/availability');
    networkDown = true;

    await expectLater(
      dio.get<dynamic>('/api/v1/venues/v1/availability'),
      throwsA(isA<DioException>()),
    );
  });

  test('writes are never answered from the cache', () async {
    await dio.get<dynamic>('/api/v1/me/favorites');
    networkDown = true;

    await expectLater(
      dio.post<dynamic>('/api/v1/me/favorites'),
      throwsA(isA<DioException>()),
    );
  });

  test('server errors are not hidden by a saved answer', () async {
    await expectLater(
      dio.get<dynamic>('/api/v1/teams/broken'),
      throwsA(
        isA<DioException>().having(
          (e) => e.response?.statusCode,
          'status',
          500,
        ),
      ),
    );
    expect(status.state.value.isOffline, isFalse);
  });

  test('query order does not matter, values do', () async {
    await dio.get<dynamic>(
      '/api/v1/venues/explore',
      queryParameters: {'city': 'cairo', 'page': 1},
    );
    networkDown = true;

    final same = await dio.get<dynamic>(
      '/api/v1/venues/explore',
      queryParameters: {'page': 1, 'city': 'cairo'},
    );
    expect(same.statusCode, 200);
    await expectLater(
      dio.get<dynamic>(
        '/api/v1/venues/explore',
        queryParameters: {'city': 'giza', 'page': 1},
      ),
      throwsA(isA<DioException>()),
    );
  });

  test(
    'with no network at all the saved answer comes without a request',
    () async {
      await dio.get<dynamic>('/api/v1/home');
      status.onConnectivityChanged([ConnectivityResult.none]);
      final before = adapter.requests.length;

      final offline = await dio.get<dynamic>('/api/v1/home');

      expect(adapter.requests.length, before);
      expect(offline.extra[OfflineCacheInterceptor.cachedAtKey], now);
    },
  );

  test('a fresh answer clears the offline state', () async {
    await dio.get<dynamic>('/api/v1/home');
    networkDown = true;
    await dio.get<dynamic>('/api/v1/home');
    expect(status.state.value.isOffline, isTrue);

    networkDown = false;
    await dio.get<dynamic>('/api/v1/home');

    expect(status.state.value, const NetworkStatusState());
  });

  test('the banner shows the oldest saved answer on screen', () async {
    await dio.get<dynamic>('/api/v1/home');
    now = now.add(const Duration(hours: 2));
    await dio.get<dynamic>('/api/v1/me');
    networkDown = true;

    await dio.get<dynamic>('/api/v1/me');
    await dio.get<dynamic>('/api/v1/home');

    expect(status.state.value.showingCachedSince, DateTime(2026, 11, 28, 10));
  });

  test('an answer that lands after sign-out is not saved', () async {
    await dio.get<dynamic>(
      '/api/v1/me',
      queryParameters: {'signOutMidway': true},
    );
    networkDown = true;

    await expectLater(
      dio.get<dynamic>('/api/v1/me', queryParameters: {'signOutMidway': true}),
      throwsA(isA<DioException>()),
    );
  });

  group('OfflineCachePolicy', () {
    test('allows read-only screens', () {
      for (final path in [
        '/api/v1/home',
        '/api/v1/venues/abc',
        '/api/v1/me/bookings',
        '/api/v1/me/bookings/123',
        '/api/v1/reference/governorates',
        '/api/v1/venue-manager/venues/v1/calendar',
        '/api/v1/venue-manager/venues/v1/bookings/b1',
      ]) {
        expect(OfflineCachePolicy.allows('GET', path), isTrue, reason: path);
      }
    });

    test('keeps slots, prices, payments and sign-in online only', () {
      for (final path in [
        '/api/v1/venues/abc/availability',
        '/api/v1/bookings/quote',
        '/api/v1/bookings/b1/payment-methods',
        '/api/v1/bookings/b1/cancel/preview',
        '/api/v1/bookings/b1/proof/upload-url',
        '/api/v1/me/sessions',
        '/api/v1/me/consents',
        '/api/v1/me/onboarding',
        '/api/v1/auth/refresh',
        '/api/v1/venue-manager/venues/v1/reports',
      ]) {
        expect(OfflineCachePolicy.allows('GET', path), isFalse, reason: path);
      }
      expect(OfflineCachePolicy.allows('POST', '/api/v1/home'), isFalse);
    });
  });
}
