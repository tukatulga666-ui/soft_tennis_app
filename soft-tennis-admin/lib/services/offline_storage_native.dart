import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:uuid/uuid.dart';

class OfflineStorage {
  OfflineStorage._();

  static final OfflineStorage instance = OfflineStorage._();
  static const FlutterSecureStorage _keyStore = FlutterSecureStorage();
  static const _databaseKeyName = 'offline_score_database_key';
  static const _deviceIdKeyName = 'offline_score_device_id';
  static const _accessTokenKeyName = 'auth_access_token';
  static const _refreshTokenKeyName = 'auth_refresh_token';

  Database? _database;
  Future<void>? _opening;

  Future<void> initialize() {
    return _opening ??= _open().catchError((Object error) {
      _opening = null;
      throw error;
    });
  }

  Future<void> _open() async {
    final directory = await getApplicationSupportDirectory();
    final path =
        '${directory.path}${Platform.pathSeparator}soft_tennis_secure.db';
    final key = await _databaseKey(path);
    final database = sqlite3.open(path);
    try {
      database.execute("PRAGMA key = '$key'");
      if (database.select('PRAGMA cipher_version').isEmpty) {
        throw StateError(
          'SQLCipher is unavailable; encrypted offline storage cannot start.',
        );
      }
      database.execute('''
        CREATE TABLE IF NOT EXISTS session (
          key TEXT PRIMARY KEY,
          value TEXT NOT NULL
        )
      ''');
      database.execute('''
        CREATE TABLE IF NOT EXISTS match_cache (
          match_id TEXT NOT NULL,
          user_id TEXT NOT NULL,
          payload TEXT NOT NULL,
          version INTEGER NOT NULL,
          PRIMARY KEY (match_id, user_id)
        )
      ''');
      database.execute('''
        CREATE TABLE IF NOT EXISTS offline_queue (
          match_id TEXT PRIMARY KEY,
          user_id TEXT NOT NULL,
          device_id TEXT NOT NULL,
          base_version INTEGER NOT NULL,
          games_team_1 INTEGER NOT NULL,
          games_team_2 INTEGER NOT NULL,
          finished INTEGER NOT NULL,
          state TEXT NOT NULL DEFAULT 'QUEUED',
          conflict_id TEXT,
          retry_count INTEGER NOT NULL DEFAULT 0,
          last_error TEXT,
          request_id TEXT NOT NULL,
          score_history TEXT,
          updated_at TEXT NOT NULL
        )
      ''');
      final queueColumns = database.select('PRAGMA table_info(offline_queue)');
      if (!queueColumns.any((column) => column['name'] == 'score_history')) {
        database.execute(
          'ALTER TABLE offline_queue ADD COLUMN score_history TEXT',
        );
      }
      if (!queueColumns.any((column) => column['name'] == 'request_id')) {
        database.execute(
          "ALTER TABLE offline_queue ADD COLUMN request_id TEXT NOT NULL DEFAULT ''",
        );
      }
      final oldQueueRows = database.select(
        "SELECT match_id FROM offline_queue WHERE request_id = ''",
      );
      const uuid = Uuid();
      for (final row in oldQueueRows) {
        database.execute(
          'UPDATE offline_queue SET request_id = ? WHERE match_id = ?',
          [uuid.v4(), row['match_id']],
        );
      }
      _database = database;
    } catch (_) {
      database.close();
      rethrow;
    }
  }

  Future<String> _databaseKey(String databasePath) async {
    final existing = await _keyStore.read(key: _databaseKeyName);
    if (existing != null) {
      if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(existing)) {
        throw StateError('Stored offline database key is invalid.');
      }
      return existing;
    }
    if (await File(databasePath).exists()) {
      throw StateError(
        'Offline database key is missing; existing queue data was preserved.',
      );
    }
    final random = Random.secure();
    final key = List<int>.generate(
      32,
      (_) => random.nextInt(256),
    ).map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
    await _keyStore.write(key: _databaseKeyName, value: key);
    return key;
  }

  Database get _db {
    final database = _database;
    if (database == null) {
      throw StateError('OfflineStorage.initialize() must complete before use.');
    }
    return database;
  }

  Future<void> saveSession({
    required String token,
    String? refreshToken,
    required String userId,
    required String role,
  }) async {
    await initialize();
    await _keyStore.write(key: _accessTokenKeyName, value: token);
    if (refreshToken != null) {
      await _keyStore.write(key: _refreshTokenKeyName, value: refreshToken);
    } else {
      await _keyStore.delete(key: _refreshTokenKeyName);
    }
    _db.execute('BEGIN IMMEDIATE');
    try {
      for (final entry in {'user_id': userId, 'role': role}.entries) {
        _db.execute(
          'INSERT INTO session(key, value) VALUES (?, ?) '
          'ON CONFLICT(key) DO UPDATE SET value = excluded.value',
          [entry.key, entry.value],
        );
      }
      _db.execute('COMMIT');
    } catch (_) {
      _db.execute('ROLLBACK');
      rethrow;
    }
  }

  Future<Map<String, String>?> readSession() async {
    await initialize();
    final rows = _db.select('SELECT key, value FROM session');
    final session = {
      for (final row in rows) row['key'] as String: row['value'] as String,
    };
    final token =
        await _keyStore.read(key: _accessTokenKeyName) ??
        session.remove('token');
    final userId = session['user_id'];
    final role = session['role'];
    if (token == null || userId == null || role == null) return null;
    await _keyStore.write(key: _accessTokenKeyName, value: token);
    if (session.containsKey('token')) {
      _db.execute("DELETE FROM session WHERE key = 'token'");
    }
    return {'token': token, 'user_id': userId, 'role': role};
  }

  Future<void> clearSession() async {
    await initialize();
    _db.execute('DELETE FROM session');
    await _keyStore.delete(key: _accessTokenKeyName);
    await _keyStore.delete(key: _refreshTokenKeyName);
  }

  Future<String?> readRefreshToken() =>
      _keyStore.read(key: _refreshTokenKeyName);

  Future<void> saveRefreshToken(String token) =>
      _keyStore.write(key: _refreshTokenKeyName, value: token);

  Future<void> clearRefreshToken() =>
      _keyStore.delete(key: _refreshTokenKeyName);

  Future<void> saveAccessToken(String token) =>
      _keyStore.write(key: _accessTokenKeyName, value: token);

  Future<void> setSessionMetadata({
    required String userId,
    required String role,
  }) async {
    await initialize();
    _db.execute('BEGIN IMMEDIATE');
    try {
      for (final entry in {'user_id': userId, 'role': role}.entries) {
        _db.execute(
          'INSERT INTO session(key, value) VALUES (?, ?) '
          'ON CONFLICT(key) DO UPDATE SET value = excluded.value',
          [entry.key, entry.value],
        );
      }
      _db.execute('COMMIT');
    } catch (_) {
      _db.execute('ROLLBACK');
      rethrow;
    }
  }

  Future<String> deviceId() async {
    final existing = await _keyStore.read(key: _deviceIdKeyName);
    if (existing != null) return existing;
    const uuid = Uuid();
    final created = uuid.v4();
    await _keyStore.write(key: _deviceIdKeyName, value: created);
    return created;
  }

  Future<void> cacheMatch({
    required String matchId,
    required String userId,
    required int version,
    required Map<String, dynamic> payload,
  }) async {
    await initialize();
    _db.execute(
      'INSERT INTO match_cache(match_id, user_id, payload, version) VALUES (?, ?, ?, ?) '
      'ON CONFLICT(match_id, user_id) DO UPDATE SET '
      'payload = excluded.payload, version = excluded.version',
      [matchId, userId, jsonEncode(payload), version],
    );
  }

  Future<Map<String, dynamic>?> readCachedMatch({
    required String matchId,
    required String userId,
  }) async {
    await initialize();
    final rows = _db.select(
      'SELECT payload, version FROM match_cache WHERE match_id = ? AND user_id = ?',
      [matchId, userId],
    );
    if (rows.isEmpty) return null;
    return {
      'match':
          jsonDecode(rows.first['payload'] as String) as Map<String, dynamic>,
      'version': rows.first['version'] as int,
    };
  }

  Future<Map<String, dynamic>?> readQueue({
    required String matchId,
    required String userId,
  }) async {
    await initialize();
    final rows = _db.select(
      'SELECT * FROM offline_queue WHERE match_id = ? AND user_id = ?',
      [matchId, userId],
    );
    if (rows.isEmpty) return null;
    return {
      'matchId': rows.first['match_id'],
      'userId': rows.first['user_id'],
      'deviceId': rows.first['device_id'],
      'baseVersion': rows.first['base_version'],
      'gamesWonTeam1': rows.first['games_team_1'],
      'gamesWonTeam2': rows.first['games_team_2'],
      'finished': (rows.first['finished'] as int) == 1,
      'state': rows.first['state'],
      'conflictId': rows.first['conflict_id'],
      'retryCount': rows.first['retry_count'],
      'lastError': rows.first['last_error'],
      'requestId': rows.first['request_id'],
      if (rows.first['score_history'] != null)
        'scoreHistory': jsonDecode(
          rows.first['score_history'] as String,
        ) as Map<String, dynamic>,
    };
  }

  Future<void> saveQueue({
    required String matchId,
    required String userId,
    required String deviceId,
    required int baseVersion,
    required int gamesWonTeam1,
    required int gamesWonTeam2,
    required bool finished,
    required Map<String, int> scoreHistory,
  }) async {
    await initialize();
    final existing = _db.select(
      'SELECT user_id FROM offline_queue WHERE match_id = ?',
      [matchId],
    );
    if (existing.isNotEmpty && existing.first['user_id'] != userId) {
      throw StateError(
        'This match has an offline queue owned by another user.',
      );
    }
    _db.execute(
      'INSERT INTO offline_queue('
      'match_id, user_id, device_id, base_version, games_team_1, games_team_2, '
      'finished, state, retry_count, request_id, score_history, updated_at'
      ') VALUES (?, ?, ?, ?, ?, ?, ?, ?, 0, ?, ?, ?) '
      'ON CONFLICT(match_id) DO UPDATE SET '
      'games_team_1 = excluded.games_team_1, '
      'games_team_2 = excluded.games_team_2, '
      'finished = excluded.finished, state = excluded.state, '
      'request_id = excluded.request_id, '
      'score_history = excluded.score_history, last_error = NULL, '
      'updated_at = excluded.updated_at '
      'WHERE offline_queue.user_id = excluded.user_id',
      [
        matchId,
        userId,
        deviceId,
        baseVersion,
        gamesWonTeam1,
        gamesWonTeam2,
        finished ? 1 : 0,
        'QUEUED',
        const Uuid().v4(),
        jsonEncode(scoreHistory),
        DateTime.now().toUtc().toIso8601String(),
      ],
    );
  }

  Future<void> markConflict({
    required String matchId,
    required String userId,
    required String conflictId,
  }) async {
    await initialize();
    final updated = _db.select(
      'SELECT match_id FROM offline_queue WHERE match_id = ? AND user_id = ?',
      [matchId, userId],
    );
    if (updated.isEmpty) {
      throw StateError('Offline queue was not found for the signed-in user.');
    }
    _db.execute(
      'UPDATE offline_queue SET state = ?, conflict_id = ?, last_error = ?, updated_at = ? '
      'WHERE match_id = ? AND user_id = ?',
      [
        'CONFLICT_PENDING',
        conflictId,
        'Admin шийдвэр хүлээгдэж байна.',
        DateTime.now().toUtc().toIso8601String(),
        matchId,
        userId,
      ],
    );
  }

  Future<int> recordAutomaticFailure({
    required String matchId,
    required String userId,
    required String message,
  }) async {
    await initialize();
    _db.execute(
      'UPDATE offline_queue SET retry_count = retry_count + 1, last_error = ?, updated_at = ? '
      'WHERE match_id = ? AND user_id = ?',
      [message, DateTime.now().toUtc().toIso8601String(), matchId, userId],
    );
    final queue = await readQueue(matchId: matchId, userId: userId);
    if (queue == null) {
      throw StateError('Offline queue disappeared during retry.');
    }
    return queue['retryCount'] as int;
  }

  Future<void> clearQueue({
    required String matchId,
    required String userId,
  }) async {
    await initialize();
    _db.execute(
      'DELETE FROM offline_queue WHERE match_id = ? AND user_id = ?',
      [matchId, userId],
    );
  }

  void close() {
    _database?.close();
    _database = null;
    _opening = null;
  }
}
