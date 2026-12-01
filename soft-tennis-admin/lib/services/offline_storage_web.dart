import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

class OfflineStorage {
  OfflineStorage._();

  static final OfflineStorage instance = OfflineStorage._();
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  Future<void> initialize() async {}

  Future<void> saveSession({
    required String token,
    String? refreshToken,
    required String userId,
    required String role,
  }) async {
    await _storage.write(key: 'jwt_token', value: token);
    await _storage.write(key: 'user_id', value: userId);
    await _storage.write(key: 'user_role', value: role);
  }

  Future<Map<String, String>?> readSession() async {
    final token = await _storage.read(key: 'jwt_token');
    final userId = await _storage.read(key: 'user_id');
    final role = await _storage.read(key: 'user_role');
    if (token == null || userId == null || role == null) return null;
    return {'token': token, 'user_id': userId, 'role': role};
  }

  Future<void> clearSession() async {
    await _storage.delete(key: 'jwt_token');
    await _storage.delete(key: 'user_id');
    await _storage.delete(key: 'user_role');
  }

  Future<String?> readRefreshToken() async => null;

  Future<void> saveRefreshToken(String token) async {}

  Future<void> clearRefreshToken() async {}

  Future<void> saveAccessToken(String token) async {
    final session = await readSession();
    if (session == null) return;
    await saveSession(
      token: token,
      userId: session['user_id']!,
      role: session['role']!,
    );
  }

  Future<void> setSessionMetadata({
    required String userId,
    required String role,
  }) async {
    final session = await readSession();
    if (session == null) return;
    await saveSession(token: session['token']!, userId: userId, role: role);
  }

  Future<String> deviceId() async {
    final existing = await _storage.read(key: 'offline_score_device_id');
    if (existing != null) return existing;
    const uuid = Uuid();
    final created = uuid.v4();
    await _storage.write(key: 'offline_score_device_id', value: created);
    return created;
  }

  Future<void> cacheMatch({
    required String matchId,
    required String userId,
    required int version,
    required Map<String, dynamic> payload,
  }) async {}

  Future<Map<String, dynamic>?> readCachedMatch({
    required String matchId,
    required String userId,
  }) async => null;

  Future<Map<String, dynamic>?> readQueue({
    required String matchId,
    required String userId,
  }) async => null;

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
    throw UnsupportedError('Web offline queue is not supported.');
  }

  Future<void> markConflict({
    required String matchId,
    required String userId,
    required String conflictId,
  }) async {
    throw UnsupportedError('Web offline queue is not supported.');
  }

  Future<int> recordAutomaticFailure({
    required String matchId,
    required String userId,
    required String message,
  }) async {
    throw UnsupportedError('Web offline queue is not supported.');
  }

  Future<void> clearQueue({
    required String matchId,
    required String userId,
  }) async {
    throw UnsupportedError('Web offline queue is not supported.');
  }

  void close() {}
}
