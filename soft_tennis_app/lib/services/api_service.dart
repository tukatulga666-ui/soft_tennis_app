import 'package:dio/dio.dart';

import '../core/config/api_config.dart';
import 'offline_storage.dart';

class ApiException implements Exception {
  const ApiException(
    this.message, {
    this.statusCode,
    this.isNetworkError = false,
  });

  final String message;
  final int? statusCode;
  final bool isNetworkError;

  @override
  String toString() => message;
}

class ApiService {
  ApiService._() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final session = await OfflineStorage.instance.readSession();
          final token = session?['token'];
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
  }

  static final ApiService instance = ApiService._();

  late final Dio _dio;

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/login',
        data: {'email': email, 'password': password},
      );
      final data = response.data;
      final token = data?['accessToken'];
      final userId = data?['userId'];
      final role = data?['role'];
      if (token is! String || userId is! String || role is! String) {
        throw const ApiException(
          'Нэвтрэлтийн хариу шаардлагатай мэдээлэлгүй байна.',
        );
      }
      await OfflineStorage.instance.saveSession(
        token: token,
        userId: userId,
        role: role,
      );
      return data!;
    } on DioException catch (error) {
      throw _asApiException(error);
    }
  }

  Future<void> logout() => OfflineStorage.instance.clearSession();

  Future<Map<String, dynamic>> getMatch(String matchId) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/matches/$matchId',
      );
      return response.data ?? <String, dynamic>{};
    } on DioException catch (error) {
      throw _asApiException(error);
    }
  }

  Future<List<Map<String, dynamic>>> getTournaments() async {
    try {
      final response = await _dio.get<List<dynamic>>('/tournaments');
      return (response.data ?? const <dynamic>[])
          .whereType<Map<String, dynamic>>()
          .toList(growable: false);
    } on DioException catch (error) {
      throw _asApiException(error);
    }
  }

  Future<Map<String, dynamic>> getTournament(String tournamentId) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/tournaments/$tournamentId',
      );
      return response.data ?? <String, dynamic>{};
    } on DioException catch (error) {
      throw _asApiException(error);
    }
  }

  Future<Map<String, dynamic>> createTournament({
    required String title,
    required String type,
    required int maxGames,
    required DateTime startDate,
    DateTime? endDate,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/tournaments',
        data: {
          'title': title,
          'type': type,
          'maxGames': maxGames,
          'startDate': startDate.toIso8601String(),
          if (endDate != null) 'endDate': endDate.toIso8601String(),
        },
      );
      return response.data ?? <String, dynamic>{};
    } on DioException catch (error) {
      throw _asApiException(error);
    }
  }

  Future<Map<String, dynamic>> getTournamentStandings(
    String tournamentId,
  ) async {
    try {
      final response = await _dio.get<List<dynamic>>(
        '/tournaments/$tournamentId/standings',
      );
      return {
        'matches': (response.data ?? const <dynamic>[])
            .whereType<Map<String, dynamic>>()
            .toList(growable: false),
      };
    } on DioException catch (error) {
      throw _asApiException(error);
    }
  }

  Future<Map<String, dynamic>> updateTournamentStatus({
    required String tournamentId,
    required String status,
  }) async {
    try {
      final response = await _dio.patch<Map<String, dynamic>>(
        '/tournaments/$tournamentId/status',
        data: {'status': status},
      );
      return response.data ?? <String, dynamic>{};
    } on DioException catch (error) {
      throw _asApiException(error);
    }
  }

  Future<Map<String, dynamic>> generatePlayoffs(String tournamentId) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/tournaments/$tournamentId/playoffs',
      );
      return response.data ?? <String, dynamic>{};
    } on DioException catch (error) {
      throw _asApiException(error);
    }
  }

  Future<List<Map<String, dynamic>>> getMatchesByTournament(
    String tournamentId,
  ) async {
    try {
      final response = await _dio.get<List<dynamic>>(
        '/matches/tournament/$tournamentId',
      );
      return (response.data ?? const <dynamic>[])
          .whereType<Map<String, dynamic>>()
          .toList(growable: false);
    } on DioException catch (error) {
      throw _asApiException(error);
    }
  }

  Future<Map<String, dynamic>> claimScorerLease(
    String matchId,
    String deviceId,
  ) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/matches/$matchId/scorer-lease',
        data: {'deviceId': deviceId},
      );
      return response.data ?? <String, dynamic>{};
    } on DioException catch (error) {
      throw _asApiException(error);
    }
  }

  Future<void> releaseScorerLease(String matchId, String deviceId) async {
    try {
      await _dio.delete<void>(
        '/matches/$matchId/scorer-lease',
        data: {'deviceId': deviceId},
      );
    } on DioException catch (error) {
      throw _asApiException(error);
    }
  }

  Future<void> takeoverScorerLease({
    required String matchId,
    required String newScorerId,
    required String explanation,
  }) async {
    try {
      await _dio.post<void>(
        '/matches/$matchId/scorer-lease/takeover',
        data: {'newScorerId': newScorerId, 'explanation': explanation},
      );
    } on DioException catch (error) {
      throw _asApiException(error);
    }
  }

  Future<List<Map<String, dynamic>>> listReferees() async {
    try {
      final response = await _dio.get<List<dynamic>>('/matches/referees');
      return (response.data ?? const <dynamic>[])
          .whereType<Map<String, dynamic>>()
          .toList(growable: false);
    } on DioException catch (error) {
      throw _asApiException(error);
    }
  }

  Future<Map<String, dynamic>> checkOfflineSync(
    String matchId,
    Map<String, dynamic> result,
  ) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/matches/$matchId/offline-sync/check',
        data: result,
      );
      return response.data ?? <String, dynamic>{};
    } on DioException catch (error) {
      throw _asApiException(error);
    }
  }

  Future<Map<String, dynamic>> syncOfflineScore(
    String matchId,
    Map<String, dynamic> result,
  ) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/matches/$matchId/offline-sync',
        data: result,
      );
      return response.data ?? <String, dynamic>{};
    } on DioException catch (error) {
      throw _asApiException(error);
    }
  }

  Future<Map<String, dynamic>> offlineConflictStatus(
    String matchId,
    String conflictId,
  ) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/matches/$matchId/offline-conflicts/$conflictId/status',
      );
      return response.data ?? <String, dynamic>{};
    } on DioException catch (error) {
      throw _asApiException(error);
    }
  }

  Future<List<Map<String, dynamic>>> pendingOfflineConflicts() async {
    try {
      final response = await _dio.get<List<dynamic>>(
        '/matches/offline-conflicts/pending',
      );
      return (response.data ?? const <dynamic>[])
          .whereType<Map<String, dynamic>>()
          .toList(growable: false);
    } on DioException catch (error) {
      throw _asApiException(error);
    }
  }

  Future<Map<String, dynamic>> resolveOfflineConflict({
    required String matchId,
    required String choice,
    required String explanation,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/matches/$matchId/offline-conflicts/resolve',
        data: {'choice': choice, 'explanation': explanation},
      );
      return response.data ?? <String, dynamic>{};
    } on DioException catch (error) {
      throw _asApiException(error);
    }
  }

  Future<Map<String, dynamic>> updateOnlineScore({
    required String matchId,
    required String deviceId,
    required int baseVersion,
    required int gamesWonTeam1,
    required int gamesWonTeam2,
    required bool finished,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/matches/$matchId/online-score',
        data: {
          'deviceId': deviceId,
          'baseVersion': baseVersion,
          'gamesWonTeam1': gamesWonTeam1,
          'gamesWonTeam2': gamesWonTeam2,
          'finished': finished,
        },
      );
      return response.data ?? <String, dynamic>{};
    } on DioException catch (error) {
      throw _asApiException(error);
    }
  }

  ApiException _asApiException(DioException error) {
    final response = error.response;
    final data = response?.data;
    final rawMessage = data is Map<String, dynamic> ? data['message'] : null;
    final message = switch (rawMessage) {
      String value => value,
      List values => values.whereType<String>().join('\n'),
      _ => null,
    };
    return ApiException(
      message ??
          (response == null
              ? 'Сүлжээнд холбогдож чадсангүй.'
              : 'Сервер хүсэлтийг боловсруулах үед алдаа гарлаа.'),
      statusCode: response?.statusCode,
      isNetworkError: response == null,
    );
  }
}
