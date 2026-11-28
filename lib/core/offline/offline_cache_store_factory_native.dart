import 'package:path_provider/path_provider.dart';

import 'cache_key_vault.dart';
import 'encrypted_cache_store.dart';
import 'offline_cache_store.dart';

/// The encrypted cache in the app's cache folder, which is not backed up.
OfflineCacheStore createOfflineCacheStore() => EncryptedCacheStore(
  directory: () async => (await getApplicationCacheDirectory()).path,
  keyVault: SecureCacheKeyVault(),
);
