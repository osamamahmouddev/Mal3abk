import 'offline_cache_store.dart';

/// Web has no encrypted SQLite here, so saved answers stay in memory.
OfflineCacheStore createOfflineCacheStore() => MemoryOfflineCacheStore();
