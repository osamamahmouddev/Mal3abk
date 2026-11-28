import 'dart:convert';

import 'package:dio/dio.dart';

import '../utils/app_logger.dart';
import 'network_status.dart';
import 'offline_cache_policy.dart';
import 'offline_cache_store.dart';

/// Saves the answers of read-only calls the policy allows and gives them back
/// when the network fails, so screens show the last data instead of an error.
///
/// Network first: a saved answer is used only when the request cannot reach
/// the server, or right away when the phone has no network at all. Saved
/// answers carry [cachedAtKey] in `Response.extra`.
class OfflineCacheInterceptor extends Interceptor {
  OfflineCacheInterceptor({
    required this.store,
    required this.networkStatus,
    bool Function(String method, String path)? isCacheable,
  }) : _isCacheable = isCacheable ?? OfflineCachePolicy.allows;

  static const String cachedAtKey = 'offline_cached_at';
  static const String _generationKey = 'offline_cache_generation';

  final OfflineCacheStore store;
  final NetworkStatus networkStatus;
  final bool Function(String method, String path) _isCacheable;

  bool _cacheable(RequestOptions options) =>
      options.responseType == ResponseType.json &&
      _isCacheable(options.method, options.uri.path);

  /// Method, path and sorted query, so `?a=1&b=2` and `?b=2&a=1` match.
  static String keyFor(RequestOptions options) {
    final uri = options.uri;
    final query = uri.queryParametersAll.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    final pairs = [
      for (final entry in query)
        for (final value in entry.value) '${entry.key}=$value',
    ];
    return '${options.method.toUpperCase()} ${uri.path}'
        '${pairs.isEmpty ? '' : '?${pairs.join('&')}'}';
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    options.extra[_generationKey] = store.generation;
    if (networkStatus.deviceOffline && _cacheable(options)) {
      final saved = await _savedResponse(options);
      if (saved != null) return handler.resolve(saved);
    }
    handler.next(options);
  }

  @override
  Future<void> onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) async {
    networkStatus.reportReachable();
    final options = response.requestOptions;
    final status = response.statusCode ?? 0;
    final data = response.data;
    if (status >= 200 &&
        status < 300 &&
        (data is Map || data is List) &&
        _cacheable(options)) {
      try {
        await store.write(
          keyFor(options),
          jsonEncode(data),
          generation: options.extra[_generationKey] as int?,
        );
      } catch (error) {
        // Saving is best effort; the request still succeeds.
        AppLogger.w('Offline cache write failed: ${error.runtimeType}');
      }
    }
    handler.next(response);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (!_isNetworkFailure(err)) {
      if (err.response != null) networkStatus.reportReachable();
      return handler.next(err);
    }
    networkStatus.reportUnreachable();
    if (_cacheable(err.requestOptions)) {
      final saved = await _savedResponse(err.requestOptions);
      if (saved != null) return handler.resolve(saved);
    }
    handler.next(err);
  }

  static bool _isNetworkFailure(DioException err) =>
      err.response == null &&
      (err.type == DioExceptionType.connectionError ||
          err.type == DioExceptionType.connectionTimeout ||
          err.type == DioExceptionType.sendTimeout ||
          err.type == DioExceptionType.receiveTimeout);

  Future<Response<dynamic>?> _savedResponse(RequestOptions options) async {
    try {
      final saved = await store.read(keyFor(options));
      if (saved == null) return null;
      networkStatus.reportShowingCached(saved.fetchedAt);
      return Response<dynamic>(
        requestOptions: options,
        data: jsonDecode(saved.body),
        statusCode: 200,
        extra: {cachedAtKey: saved.fetchedAt},
      );
    } catch (error) {
      AppLogger.w('Offline cache read failed: ${error.runtimeType}');
      return null;
    }
  }
}
