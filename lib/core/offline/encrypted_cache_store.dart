import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

import '../utils/app_logger.dart';
import 'cache_key_vault.dart';
import 'offline_cache_store.dart';

/// The offline cache in an encrypted SQLite file.
///
/// The whole file (tables, indexes, journal) is encrypted with the SQLCipher
/// v4 scheme of SQLite3MultipleCiphers: AES-256 with an HMAC-SHA512 per page.
/// The key is random, lives in the keystore and is passed raw, so opening
/// skips the slow passphrase derivation. The file sits in the app's cache
/// folder, which is never backed up.
///
/// The data is disposable: a file that will not open (lost key, damage) is
/// deleted and made again.
class EncryptedCacheStore implements OfflineCacheStore {
  EncryptedCacheStore({
    required this.directory,
    required this.keyVault,
    this.maxAge = const Duration(days: 14),
    this.maxEntries = 400,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  static const String fileName = 'offline_cache.db';
  static const int _schemaVersion = 1;

  /// Where the file goes (the app cache folder in the app).
  final Future<String> Function() directory;
  final CacheKeyVault keyVault;

  /// Answers older than this are not shown and get deleted.
  final Duration maxAge;

  /// The newest answers kept; older ones are deleted when the file opens.
  final int maxEntries;

  final DateTime Function() _now;
  Future<Database>? _opening;

  @override
  int generation = 0;

  Future<Database> _db() => _opening ??= _open().catchError((Object error) {
    _opening = null;
    throw error;
  });

  Future<String> _path() async => p.join(await directory(), fileName);

  Future<Database> _open() async {
    final path = await _path();
    final key = await keyVault.readOrCreate();
    try {
      return _openWithKey(path, key);
    } on SqliteException catch (error) {
      AppLogger.w('Offline cache unreadable (${error.resultCode}); recreated');
      _deleteFiles(path);
      return _openWithKey(path, key);
    }
  }

  Database _openWithKey(String path, String hexKey) {
    final db = sqlite3.open(path);
    try {
      db
        ..execute("PRAGMA cipher = 'sqlcipher';")
        ..execute('PRAGMA legacy = 4;')
        ..execute("PRAGMA key = \"x'$hexKey'\";")
        // Fails here with a wrong key or a damaged file.
        ..select('SELECT count(*) FROM sqlite_master;');
      if (db.userVersion < _schemaVersion) {
        db
          ..execute(
            'CREATE TABLE IF NOT EXISTS cache_entries ('
            'key TEXT PRIMARY KEY NOT NULL, '
            'body TEXT NOT NULL, '
            'fetched_at INTEGER NOT NULL)',
          )
          ..userVersion = _schemaVersion;
      }
      _prune(db);
      return db;
    } catch (_) {
      db.close();
      rethrow;
    }
  }

  void _prune(Database db) {
    final cutoff = _now().subtract(maxAge).millisecondsSinceEpoch;
    db
      ..execute('DELETE FROM cache_entries WHERE fetched_at < ?', [cutoff])
      ..execute(
        'DELETE FROM cache_entries WHERE key NOT IN '
        '(SELECT key FROM cache_entries ORDER BY fetched_at DESC LIMIT ?)',
        [maxEntries],
      );
  }

  @override
  Future<CachedResponse?> read(String key) async {
    final rows = (await _db()).select(
      'SELECT body, fetched_at FROM cache_entries WHERE key = ?',
      [key],
    );
    if (rows.isEmpty) return null;
    final fetchedAt = DateTime.fromMillisecondsSinceEpoch(
      rows.first['fetched_at'] as int,
    );
    if (_now().difference(fetchedAt) > maxAge) return null;
    return CachedResponse(
      body: rows.first['body'] as String,
      fetchedAt: fetchedAt,
    );
  }

  @override
  Future<void> write(String key, String body, {int? generation}) async {
    if (generation != null && generation != this.generation) return;
    final db = await _db();
    if (generation != null && generation != this.generation) return;
    db.execute(
      'INSERT OR REPLACE INTO cache_entries (key, body, fetched_at) '
      'VALUES (?, ?, ?)',
      [key, body, _now().millisecondsSinceEpoch],
    );
  }

  /// Closes the file; the next call opens it again.
  Future<void> close() async {
    final opening = _opening;
    _opening = null;
    if (opening == null) return;
    try {
      (await opening).close();
    } catch (_) {}
  }

  @override
  Future<void> clear() async {
    generation++;
    await close();
    _deleteFiles(await _path());
    // A new key next time, so nothing from this session can be read again.
    await keyVault.delete();
  }

  static void _deleteFiles(String path) {
    for (final suffix in const ['', '-journal', '-wal', '-shm']) {
      final file = File('$path$suffix');
      if (file.existsSync()) file.deleteSync();
    }
  }
}
