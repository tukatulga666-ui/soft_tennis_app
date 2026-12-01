import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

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
        extra: kIsWeb ? const {'withCredentials': true} : const {},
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
        onError: (error, handler) async {
          final options = error.requestOptions;
          final isAuthRequest = _doesNotSupportRefresh(options.path);
          if (error.response?.statusCode != 401 ||
              isAuthRequest ||
              options.extra['authRetry'] == true) {
            handler.next(error);
            return;
          }

          try {
            await _refreshSession();
            final session = await OfflineStorage.instance.readSession();
            final token = session?['token'];
            if (token == null || token.isEmpty) {
              await OfflineStorage.instance.clearSession();
              handler.next(error);
              return;
            }
            options
              ..headers['Authorization'] = 'Bearer $token'
              ..extra['authRetry'] = true;
            handler.resolve(await _dio.fetch<Object?>(options));
          } on ApiException catch (refreshError) {
            if (refreshError.statusCode == 401) {
              await OfflineStorage.instance.clearSession();
              handler.next(error);
              return;
            }
            handler.reject(
              DioException(
                requestOptions: options,
                error: refreshError,
                message: refreshError.message,
              ),
            );
          } on DioException catch (refreshError) {
            if (refreshError.response?.statusCode == 401) {
              await OfflineStorage.instance.clearSession();
              handler.next(error);
              return;
            }
            handler.reject(refreshError);
          } on Object catch (refreshError, stackTrace) {
            handler.reject(
              DioException(
                requestOptions: options,
                error: refreshError,
                stackTrace: stackTrace,
              ),
            );
          }
        },
      ),
    );
  }

  static final ApiService instance = ApiService._();

  late final Dio _dio;
  Future<void>? _refreshing;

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
        refreshToken: data?['refreshToken'] as String?,
        userId: userId,
        role: role,
      );
      return data!;
    } on DioException catch (error) {
      throw _asApiException(error);
    }
  }

  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String name,
    required String gender,
    required String role,
    String? surname,
    DateTime? birthDate,
    String? phone,
    String? clubName,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/register',
        data: {
          'email': email.trim(),
          'password': password,
          'name': name.trim(),
          'gender': gender,
          'role': role,
          if (surname != null && surname.trim().isNotEmpty)
            'surname': surname.trim(),
          if (birthDate != null)
            'birthDate': birthDate.toUtc().toIso8601String(),
          if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
          if (clubName != null && clubName.trim().isNotEmpty)
            'clubName': clubName.trim(),
        },
      );
      return response.data ?? <String, dynamic>{};
    } on DioException catch (error) {
      throw _asApiException(error);
    }
  }

  Future<Map<String, dynamic>> requestPasswordReset(String email) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/forgot-password',
        data: {'email': email.trim()},
      );
      return response.data ?? <String, dynamic>{};
    } on DioException catch (error) {
      throw _asApiException(error);
    }
  }

  Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/reset-password',
        data: {'email': email.trim(), 'code': code, 'newPassword': newPassword},
      );
      await OfflineStorage.instance.clearSession();
      return response.data ?? <String, dynamic>{};
    } on DioException catch (error) {
      throw _asApiException(error);
    }
  }

  Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/change-password',
        data: {'currentPassword': currentPassword, 'newPassword': newPassword},
      );
      await OfflineStorage.instance.clearSession();
      return response.data ?? <String, dynamic>{};
    } on DioException catch (error) {
      throw _asApiException(error);
    }
  }

  Future<Map<String, String>?> restoreSession() async {
    final session = await OfflineStorage.instance.readSession();
    if (session == null) return null;
    try {
      await _dio.get<Map<String, dynamic>>('/auth/me');
      return await OfflineStorage.instance.readSession();
    } on DioException catch (error) {
      final statusCode = error.response?.statusCode;
      if (statusCode == 400 || statusCode == 401) {
        await OfflineStorage.instance.clearSession();
        return null;
      }
      throw _asApiException(error);
    }
  }

  Future<Map<String, dynamic>> getProfile() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/auth/me');
      final profile = response.data;
      if (profile == null) {
        throw const ApiException('Профайлын мэдээлэл олдсонгүй.');
      }
      return profile;
    } on DioException catch (error) {
      throw _asApiException(error);
    }
  }

  Future<Map<String, dynamic>> getAdminDashboard({
    required DateTime from,
    required DateTime until,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/dashboard/admin',
        queryParameters: {
          'from': from.toUtc().toIso8601String(),
          'until': until.toUtc().toIso8601String(),
        },
      );
      final dashboard = response.data;
      if (dashboard == null) {
        throw const ApiException('Удирдлагын самбарын мэдээлэл олдсонгүй.');
      }
      return dashboard;
    } on DioException catch (error) {
      throw _asApiException(error);
    }
  }

  Future<void> logout() async {
    try {
      final refreshToken = kIsWeb
          ? null
          : await OfflineStorage.instance.readRefreshToken();
      if (kIsWeb || refreshToken != null) {
        await _dio.post<void>(
          '/auth/logout',
          data: refreshToken == null
              ? <String, dynamic>{}
              : {'refreshToken': refreshToken},
        );
      }
    } on DioException catch (error) {
      throw _asApiException(error);
    } finally {
      await OfflineStorage.instance.clearSession();
    }
  }

  Future<void> _refreshSession() {
    return _refreshing ??= _performRefresh().whenComplete(() {
      _refreshing = null;
    });
  }

  Future<void> _performRefresh() async {
    final session = await OfflineStorage.instance.readSession();
    if (session == null) {
      throw const ApiException(
        'Нэвтрэх хугацаа дууссан байна.',
        statusCode: 401,
      );
    }
    final refreshToken = kIsWeb
        ? null
        : await OfflineStorage.instance.readRefreshToken();
    if (!kIsWeb && (refreshToken == null || refreshToken.isEmpty)) {
      throw const ApiException('Refresh token байхгүй байна.', statusCode: 401);
    }

    final response = await _dio.post<Map<String, dynamic>>(
      '/auth/refresh',
      data: refreshToken == null
          ? <String, dynamic>{}
          : {'refreshToken': refreshToken},
      options: Options(extra: const {'authRetry': true}),
    );
    final data = response.data;
    final accessToken = data?['accessToken'];
    if (accessToken is! String || accessToken.isEmpty) {
      throw const ApiException('Refresh хариу шаардлагатай мэдээлэлгүй байна.');
    }
    await OfflineStorage.instance.saveAccessToken(accessToken);
    final rotatedRefreshToken = data?['refreshToken'];
    if (!kIsWeb && rotatedRefreshToken is String) {
      await OfflineStorage.instance.saveRefreshToken(rotatedRefreshToken);
    }
  }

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

  Future<Map<String, dynamic>> updateTournamentDetails({
    required String tournamentId,
    required String title,
    required DateTime startDate,
    DateTime? endDate,
  }) async {
    try {
      final response = await _dio.patch<Map<String, dynamic>>(
        '/tournaments/$tournamentId',
        data: {
          'title': title,
          'startDate': startDate.toIso8601String(),
          'endDate': endDate?.toIso8601String(),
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

  Future<Map<String, dynamic>> assignTournamentGroups({
    required String tournamentId,
    required List<Map<String, dynamic>> groups,
  }) async {
    try {
      final response = await _dio.patch<Map<String, dynamic>>(
        '/tournaments/$tournamentId/groups',
        data: {'groups': groups},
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

  Future<Map<String, dynamic>> createTeam({
    required String tournamentId,
    required List<String> userIds,
    String? name,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/teams',
        data: {
          'tournamentId': tournamentId,
          'userIds': userIds,
          if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
        },
      );
      return response.data ?? <String, dynamic>{};
    } on DioException catch (error) {
      throw _asApiException(error);
    }
  }

  Future<Map<String, dynamic>> createMatch({
    required String tournamentId,
    required String team1Id,
    required String team2Id,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/matches',
        data: {
          'tournamentId': tournamentId,
          'team1Id': team1Id,
          'team2Id': team2Id,
        },
      );
      return response.data ?? <String, dynamic>{};
    } on DioException catch (error) {
      throw _asApiException(error);
    }
  }

  Future<Map<String, dynamic>> updateMatchSchedule({
    required String matchId,
    required int courtNumber,
    required DateTime startTime,
  }) async {
    try {
      final response = await _dio.patch<Map<String, dynamic>>(
        '/matches/$matchId/schedule',
        data: {
          'courtNumber': courtNumber,
          'startTime': startTime.toUtc().toIso8601String(),
        },
      );
      return response.data ?? <String, dynamic>{};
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

  Future<Map<String, dynamic>> getUsers({
    String search = '',
    String? role,
    bool? active,
    String? registrationStatus,
    int page = 1,
    int pageSize = 25,
  }) async {
    try {
      final activeFilter = active == null ? null : {'active': active};
      final response = await _dio.get<Map<String, dynamic>>(
        '/users',
        queryParameters: {
          if (search.trim().isNotEmpty) 'search': search.trim(),
          if (role != null && role.isNotEmpty) 'role': role,
          ...?activeFilter,
          if (registrationStatus != null && registrationStatus.isNotEmpty)
            'registrationStatus': registrationStatus,
          'page': page,
          'pageSize': pageSize,
        },
      );
      return response.data ?? <String, dynamic>{};
    } on DioException catch (error) {
      throw _asApiException(error);
    }
  }

  Future<Map<String, dynamic>> getUser(String userId) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/users/$userId');
      return response.data ?? <String, dynamic>{};
    } on DioException catch (error) {
      throw _asApiException(error);
    }
  }

  Future<Map<String, dynamic>> approveRefereeRegistration(String userId) async {
    try {
      final response = await _dio.patch<Map<String, dynamic>>(
        '/users/$userId/registration/approve',
      );
      return response.data ?? <String, dynamic>{};
    } on DioException catch (error) {
      throw _asApiException(error);
    }
  }

  Future<Map<String, dynamic>> rejectRefereeRegistration(String userId) async {
    try {
      final response = await _dio.patch<Map<String, dynamic>>(
        '/users/$userId/registration/reject',
      );
      return response.data ?? <String, dynamic>{};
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
    required Map<String, int> scoreHistory,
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
          'scoreHistory': scoreHistory,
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

  bool _doesNotSupportRefresh(String path) {
    return const [
      '/auth/login',
      '/auth/register',
      '/auth/refresh',
      '/auth/logout',
      '/auth/forgot-password',
      '/auth/reset-password',
    ].any(path.endsWith);
  }
}
