import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/offline/cache_key_vault.dart';
import 'package:mal3abk/core/offline/encrypted_cache_store.dart';
import 'package:sqlite3/sqlite3.dart';

class _FakeVault implements CacheKeyVault {
  _FakeVault(this.key);

  String? key;
  int deletes = 0;

  @override
  Future<String> readOrCreate() async => key ??= 'b' * 64;

  @override
  Future<void> delete() async {
    deletes++;
    key = null;
  }
}

void main() {
  late Directory dir;
  late DateTime now;
  final opened = <EncryptedCacheStore>[];

  setUp(() {
    dir = Directory.systemTemp.createTempSync('offline_cache_test');
    now = DateTime(2026, 11, 28, 12);
  });

  tearDown(() async {
    for (final cache in opened) {
      await cache.close();
    }
    opened.clear();
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });

  EncryptedCacheStore store(_FakeVault vault, {int maxEntries = 400}) {
    final cache = EncryptedCacheStore(
      directory: () async => dir.path,
      keyVault: vault,
      maxEntries: maxEntries,
      now: () => now,
    );
    opened.add(cache);
    return cache;
  }

  File dbFile() => File('${dir.path}/${EncryptedCacheStore.fileName}');

  test('saves and reads back an answer with its time', () async {
    final cache = store(_FakeVault('a' * 64));
    await cache.write('GET /api/v1/home', '{"name":"Malab"}');

    final entry = await cache.read('GET /api/v1/home');

    expect(entry?.body, '{"name":"Malab"}');
    expect(entry?.fetchedAt, now);
    expect(await cache.read('GET /other'), isNull);
  });

  test('the file on disk is encrypted', () async {
    final cache = store(_FakeVault('a' * 64));
    await cache.write('GET /api/v1/me/bookings', '{"player":"PLAINTEXT_MARK"}');
    await cache.close();

    final bytes = dbFile().readAsBytesSync();
    final text = String.fromCharCodes(bytes);
    expect(text.contains('PLAINTEXT_MARK'), isFalse);
    expect(text.contains('cache_entries'), isFalse);
    expect(text.startsWith('SQLite format 3'), isFalse);

    // Plain SQLite cannot read it without the key.
    final raw = sqlite3.open(dbFile().path);
    expect(
      () => raw.select('SELECT count(*) FROM sqlite_master'),
      throwsA(isA<SqliteException>()),
    );
    raw.close();
  });

  test('a file that does not open with the key is replaced', () async {
    final first = store(_FakeVault('a' * 64));
    await first.write('k', 'v');
    await first.close();

    final other = store(_FakeVault('c' * 64));
    expect(await other.read('k'), isNull);
    await other.write('k2', 'v2');
    expect((await other.read('k2'))?.body, 'v2');
  });

  test('old answers are not shown and are deleted', () async {
    final vault = _FakeVault('a' * 64);
    final cache = store(vault);
    await cache.write('old', 'x');
    now = now.add(const Duration(days: 15));

    expect(await cache.read('old'), isNull);
  });

  test('keeps only the newest answers', () async {
    final vault = _FakeVault('a' * 64);
    var cache = store(vault, maxEntries: 2);
    for (final key in ['a', 'b', 'c']) {
      await cache.write(key, key);
      now = now.add(const Duration(minutes: 1));
    }
    await cache.close();

    cache = store(vault, maxEntries: 2);
    expect(await cache.read('a'), isNull);
    expect((await cache.read('b'))?.body, 'b');
    expect((await cache.read('c'))?.body, 'c');
  });

  test('clear deletes the file and the key', () async {
    final vault = _FakeVault('a' * 64);
    final cache = store(vault);
    await cache.write('k', 'v');

    await cache.clear();

    expect(dbFile().existsSync(), isFalse);
    expect(vault.deletes, 1);
    expect(await cache.read('k'), isNull);
  });
}
