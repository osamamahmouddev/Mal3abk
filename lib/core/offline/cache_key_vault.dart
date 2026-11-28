import 'dart:math';

import '../local_storage/secure_storage.dart';

/// Holds the random key of the encrypted cache database in the platform
/// keystore (Android Keystore / iOS Keychain, this device only), never in
/// code, preferences or logs.
abstract class CacheKeyVault {
  /// The 256-bit key as 64 hex characters, made on first use.
  Future<String> readOrCreate();

  Future<void> delete();
}

class SecureCacheKeyVault implements CacheKeyVault {
  SecureCacheKeyVault({Random? random}) : _random = random ?? Random.secure();

  static const String _storageKey = 'offline_cache_db_key';

  final Random _random;

  @override
  Future<String> readOrCreate() async {
    final saved = await SharedPrefHelper.getSecuredString(_storageKey);
    if (saved.length == 64) return saved;
    final key = List.generate(
      32,
      (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    await SharedPrefHelper.setSecuredString(_storageKey, key);
    return key;
  }

  @override
  Future<void> delete() => SharedPrefHelper.removeSecuredData(_storageKey);
}
