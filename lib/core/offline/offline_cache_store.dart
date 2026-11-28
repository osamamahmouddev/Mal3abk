/// One saved API answer: the JSON body and when it came from the server.
class CachedResponse {
  const CachedResponse({required this.body, required this.fetchedAt});

  final String body;
  final DateTime fetchedAt;
}

/// Last good answers of read-only API calls, shown when the phone is offline.
/// Only a copy for display: the server stays the source of truth.
abstract class OfflineCacheStore {
  Future<CachedResponse?> read(String key);

  /// Goes up on every [clear]. A request records it when it starts, so an
  /// answer that lands after a sign-out is not saved for the next account.
  int get generation;

  /// Saves [body] unless [generation] is given and the cache was cleared
  /// since.
  Future<void> write(String key, String body, {int? generation});

  /// Deletes every saved answer. Called on sign-out, so one account never
  /// sees another one's data.
  Future<void> clear();
}

/// Keeps answers in memory only. Used where the encrypted database is not
/// available (web) and in tests.
class MemoryOfflineCacheStore implements OfflineCacheStore {
  MemoryOfflineCacheStore({DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final DateTime Function() _now;
  final Map<String, CachedResponse> _entries = {};

  @override
  int generation = 0;

  @override
  Future<CachedResponse?> read(String key) async => _entries[key];

  @override
  Future<void> write(String key, String body, {int? generation}) async {
    if (generation != null && generation != this.generation) return;
    _entries[key] = CachedResponse(body: body, fetchedAt: _now());
  }

  @override
  Future<void> clear() async {
    generation++;
    _entries.clear();
  }
}
