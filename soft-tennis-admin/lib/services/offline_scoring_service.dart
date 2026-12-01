import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

import 'api_service.dart';
import 'offline_storage.dart';

class OfflineScoringService extends ChangeNotifier {
  OfflineScoringService({
    ApiService? api,
    OfflineStorage? storage,
    Connectivity? connectivity,
  }) : _api = api ?? ApiService.instance,
       _storage = storage ?? OfflineStorage.instance,
       _connectivity = connectivity ?? Connectivity();

  final ApiService _api;
  final OfflineStorage _storage;
  final Connectivity _connectivity;

  bool isSyncing = false;
  bool syncError = false;
  String? syncMessage;
  Map<String, dynamic>? latestState;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  final Set<String> _activeSyncs = {};

  Future<Map<String, dynamic>> openMatch(String matchId) async {
    final session = await _storage.readSession();
    final userId = session?['user_id'];
    if (userId == null || userId.isEmpty) {
      throw const ApiException('Эхлээд нэвтэрнэ үү.', statusCode: 401);
    }

    final deviceId = await _storage.deviceId();
    try {
      final match = await _api.getMatch(matchId);
      final version = match['version'] as int? ?? 0;
      final queue = await _storage.readQueue(matchId: matchId, userId: userId);
      if (match['status'] != 'CONFLICT_PENDING' &&
          match['status'] != 'COMPLETED' &&
          match['status'] != 'FINISHED') {
        await _api.claimScorerLease(matchId, deviceId);
        match['localLeaseUserId'] = userId;
        match['localDeviceId'] = deviceId;
      }
      await _storage.cacheMatch(
        matchId: matchId,
        userId: userId,
        version: version,
        payload: match,
      );
      final current =
          queue ??
          {
            'gamesWonTeam1': match['gamesWonTeam1'] as int? ?? 0,
            'gamesWonTeam2': match['gamesWonTeam2'] as int? ?? 0,
            'finished':
                match['status'] == 'COMPLETED' || match['status'] == 'FINISHED',
            'baseVersion': version,
            'state': match['status'],
            'retryCount': 0,
          };
      final scoreHistory =
          queue?['scoreHistory'] as Map<String, dynamic>? ??
          (match['scoreHistory'] is Map
              ? Map<String, dynamic>.from(match['scoreHistory'] as Map)
              : {'team1Points': 0, 'team2Points': 0});
      final state = {
        'match': match,
        'userId': userId,
        'deviceId': deviceId,
        'version': queue?['baseVersion'] as int? ?? version,
        'gamesWonTeam1': current['gamesWonTeam1'],
        'gamesWonTeam2': current['gamesWonTeam2'],
        'scoreHistory': scoreHistory,
        'finished': current['finished'],
        'queueState': current['state'],
        'retryCount': current['retryCount'],
        'canScore':
            queue?['state'] != 'CONFLICT_PENDING' &&
            match['status'] != 'CONFLICT_PENDING' &&
            match['status'] != 'COMPLETED' &&
            match['status'] != 'FINISHED',
        'isQueued': queue != null,
      };
      latestState = state;
      return state;
    } on ApiException catch (error) {
      if (!error.isNetworkError) rethrow;
      final cached = await _storage.readCachedMatch(
        matchId: matchId,
        userId: userId,
      );
      if (cached == null) rethrow;
      final match = cached['match'] as Map<String, dynamic>;
      final queue = await _storage.readQueue(matchId: matchId, userId: userId);
      final hasLease =
          match['localLeaseUserId'] == userId &&
          match['localDeviceId'] == deviceId;
      if (!hasLease && queue == null) {
        throw const ApiException(
          'Офлайн scoring эхлүүлэхээс өмнө шүүгч онлайн үед тоглолтын scorer эрх авсан байх шаардлагатай.',
        );
      }
      final current = queue ?? <String, dynamic>{};
      final scoreHistory =
          queue?['scoreHistory'] as Map<String, dynamic>? ??
          (match['scoreHistory'] is Map
              ? Map<String, dynamic>.from(match['scoreHistory'] as Map)
              : {'team1Points': 0, 'team2Points': 0});
      final state = {
        'match': match,
        'userId': userId,
        'deviceId': deviceId,
        'version': current['baseVersion'] as int? ?? cached['version'] as int,
        'gamesWonTeam1':
            current['gamesWonTeam1'] as int? ??
            match['gamesWonTeam1'] as int? ??
            0,
        'gamesWonTeam2':
            current['gamesWonTeam2'] as int? ??
            match['gamesWonTeam2'] as int? ??
            0,
        'scoreHistory': scoreHistory,
        'finished': current['finished'] as bool? ?? false,
        'queueState': current['state'] ?? match['status'],
        'retryCount': current['retryCount'] as int? ?? 0,
        'canScore':
            hasLease &&
            queue?['state'] != 'CONFLICT_PENDING' &&
            match['status'] != 'CONFLICT_PENDING' &&
            match['status'] != 'COMPLETED' &&
            match['status'] != 'FINISHED',
        'isQueued': queue != null,
      };
      latestState = state;
      return state;
    }
  }

  Future<Map<String, dynamic>> updateScore({
    required Map<String, dynamic> state,
    required int gamesWonTeam1,
    required int gamesWonTeam2,
    required bool finished,
    required Map<String, int> scoreHistory,
  }) async {
    if (state['canScore'] != true) {
      throw const ApiException('Энэ тоглолтод оноо өөрчлөх боломжгүй.');
    }
    if (finished && gamesWonTeam1 == gamesWonTeam2) {
      throw const ApiException(
        'Дуусгахын өмнө ялагчийн оноо тэнцүү биш байх ёстой.',
      );
    }
    final matchId = state['match']['id'] as String;
    final userId = state['userId'] as String;
    final deviceId = state['deviceId'] as String;
    final baseVersion = state['version'] as int;
    if (kIsWeb) {
      final response = await _api.updateOnlineScore(
        matchId: matchId,
        deviceId: deviceId,
        baseVersion: baseVersion,
        gamesWonTeam1: gamesWonTeam1,
        gamesWonTeam2: gamesWonTeam2,
        finished: finished,
        scoreHistory: scoreHistory,
      );
      final match = response['match'] as Map<String, dynamic>;
      await _storage.cacheMatch(
        matchId: matchId,
        userId: userId,
        version: match['version'] as int,
        payload: match,
      );
      final updatedState = {
        ...state,
        'match': match,
        'version': match['version'],
        'gamesWonTeam1': gamesWonTeam1,
        'gamesWonTeam2': gamesWonTeam2,
        'scoreHistory': scoreHistory,
        'finished': finished,
        'canScore': !finished,
        'queueState': 'SYNCED',
        'isQueued': false,
      };
      latestState = updatedState;
      return updatedState;
    }

    await _storage.saveQueue(
      matchId: matchId,
      userId: userId,
      deviceId: deviceId,
      baseVersion: baseVersion,
      gamesWonTeam1: gamesWonTeam1,
      gamesWonTeam2: gamesWonTeam2,
      finished: finished,
      scoreHistory: scoreHistory,
    );
    final updated = {
      ...state,
      'gamesWonTeam1': gamesWonTeam1,
      'gamesWonTeam2': gamesWonTeam2,
      'scoreHistory': scoreHistory,
      'finished': finished,
      'queueState': 'QUEUED',
      'isQueued': true,
      'canScore': !finished,
    };
    latestState = updated;
    notifyListeners();
    unawaited(_automaticSync(matchId));
    return updated;
  }

  Future<void> startAutomaticSync(String matchId) async {
    await _automaticSync(matchId);
  }

  Future<void> manualRetry(String matchId) async {
    if (_activeSyncs.contains(matchId)) return;
    _activeSyncs.add(matchId);
    try {
      await _sync(matchId, automatic: false);
    } finally {
      _activeSyncs.remove(matchId);
    }
  }

  Future<void> _automaticSync(String matchId) async {
    if (_activeSyncs.contains(matchId)) return;
    _activeSyncs.add(matchId);
    try {
      for (var attempt = 0; attempt < 5; attempt += 1) {
        final session = await _storage.readSession();
        final userId = session?['user_id'];
        if (userId == null) return;
        final queue = await _storage.readQueue(
          matchId: matchId,
          userId: userId,
        );
        if (queue == null) return;
        final retryCount = queue['retryCount'] as int;
        if (retryCount >= 5) {
          syncMessage =
              'Автомат sync-ийн 5 оролдлого дууссан. Гараар дахин оролдоно уу.';
          syncError = true;
          notifyListeners();
          return;
        }
        if (retryCount > 0) {
          await Future<void>.delayed(Duration(seconds: 1 << (retryCount - 1)));
        }
        final outcome = await _sync(matchId, automatic: true);
        if (outcome != 'RETRY') return;
      }
    } finally {
      _activeSyncs.remove(matchId);
      isSyncing = false;
      notifyListeners();
    }
  }

  Future<String> _sync(String matchId, {required bool automatic}) async {
    final session = await _storage.readSession();
    final userId = session?['user_id'];
    if (userId == null) {
      syncMessage =
          'Дахин sync хийхийн өмнө queue-г үүсгэсэн хэрэглэгчээр нэвтэрнэ үү.';
      syncError = true;
      notifyListeners();
      return 'ERROR';
    }
    final queue = await _storage.readQueue(matchId: matchId, userId: userId);
    if (queue == null) return 'EMPTY';
    if (queue['state'] == 'CONFLICT_PENDING') {
      return _checkResolvedConflict(matchId, userId, queue);
    }

    isSyncing = true;
    syncError = false;
    syncMessage = 'Sync хийж байна…';
    notifyListeners();
    final result = {
      'deviceId': queue['deviceId'],
      'baseVersion': queue['baseVersion'],
      'gamesWonTeam1': queue['gamesWonTeam1'],
      'gamesWonTeam2': queue['gamesWonTeam2'],
      'finished': queue['finished'],
      if (queue['scoreHistory'] is Map<String, dynamic>)
        'scoreHistory': queue['scoreHistory'],
      'requestId': queue['requestId'],
    };
    try {
      final check = await _api.checkOfflineSync(matchId, result);
      if (check['state'] == 'CONFLICT_PENDING') {
        await _storage.markConflict(
          matchId: matchId,
          userId: userId,
          conflictId: check['conflictId'] as String,
        );
        syncMessage = 'Зөрчил илэрлээ. Admin шийдвэрийг хүлээнэ үү.';
        syncError = false;
        latestState = {
          ...?latestState,
          'queueState': 'CONFLICT_PENDING',
          'canScore': false,
        };
        notifyListeners();
        return 'CONFLICT';
      }
      final response = await _api.syncOfflineScore(matchId, result);
      if (response['state'] == 'CONFLICT_PENDING') {
        await _storage.markConflict(
          matchId: matchId,
          userId: userId,
          conflictId: response['conflictId'] as String,
        );
        syncMessage = 'Зөрчил илэрлээ. Admin шийдвэрийг хүлээнэ үү.';
        syncError = false;
        latestState = {
          ...?latestState,
          'queueState': 'CONFLICT_PENDING',
          'canScore': false,
        };
        notifyListeners();
        return 'CONFLICT';
      }
      final match = response['match'] as Map<String, dynamic>;
      await _storage.cacheMatch(
        matchId: matchId,
        userId: userId,
        version: match['version'] as int,
        payload: match,
      );
      await _storage.clearQueue(matchId: matchId, userId: userId);
      latestState = {
        ...?latestState,
        'match': match,
        'version': match['version'],
        'gamesWonTeam1': match['gamesWonTeam1'],
        'gamesWonTeam2': match['gamesWonTeam2'],
        'scoreHistory': match['scoreHistory'] is Map
            ? Map<String, dynamic>.from(match['scoreHistory'] as Map)
            : {'team1Points': 0, 'team2Points': 0},
        'finished':
            match['status'] == 'COMPLETED' || match['status'] == 'FINISHED',
        'queueState': 'SYNCED',
        'isQueued': false,
        'canScore':
            match['status'] != 'COMPLETED' && match['status'] != 'FINISHED',
      };
      syncMessage = 'Sync амжилттай.';
      syncError = false;
      notifyListeners();
      return 'SYNCED';
    } on ApiException catch (error) {
      syncMessage = error.message;
      syncError = true;
      if (!automatic ||
          (!error.isNetworkError &&
              error.statusCode != null &&
              error.statusCode! < 500)) {
        notifyListeners();
        return 'ERROR';
      }
      final failures = await _storage.recordAutomaticFailure(
        matchId: matchId,
        userId: userId,
        message: error.message,
      );
      if (failures >= 5) {
        syncMessage = 'Автомат sync амжилтгүй. Гараар дахин оролдоно уу.';
        syncError = true;
        notifyListeners();
        return 'ERROR';
      }
      notifyListeners();
      return 'RETRY';
    } finally {
      isSyncing = false;
      notifyListeners();
    }
  }

  Future<String> _checkResolvedConflict(
    String matchId,
    String userId,
    Map<String, dynamic> queue,
  ) async {
    final conflictId = queue['conflictId'] as String?;
    if (conflictId == null) {
      syncMessage = 'Conflict бүртгэлийн дугаар дутуу байна.';
      syncError = true;
      notifyListeners();
      return 'ERROR';
    }
    try {
      final status = await _api.offlineConflictStatus(matchId, conflictId);
      if (status['state'] != 'RESOLVED') {
        syncMessage = 'Admin шийдвэр гаргахыг хүлээж байна.';
        syncError = false;
        notifyListeners();
        return 'CONFLICT';
      }
      final match = await _api.getMatch(matchId);
      await _storage.cacheMatch(
        matchId: matchId,
        userId: userId,
        version: match['version'] as int,
        payload: match,
      );
      await _storage.clearQueue(matchId: matchId, userId: userId);
      latestState = {
        ...?latestState,
        'match': match,
        'version': match['version'],
        'gamesWonTeam1': match['gamesWonTeam1'],
        'gamesWonTeam2': match['gamesWonTeam2'],
        'scoreHistory': match['scoreHistory'] is Map
            ? Map<String, dynamic>.from(match['scoreHistory'] as Map)
            : {'team1Points': 0, 'team2Points': 0},
        'finished':
            match['status'] == 'COMPLETED' || match['status'] == 'FINISHED',
        'queueState': 'RESOLVED',
        'isQueued': false,
        'canScore': false,
      };
      syncMessage = 'Admin шийдвэр серверт хадгалагдсан. Queue цэвэрлэгдлээ.';
      syncError = false;
      notifyListeners();
      return 'SYNCED';
    } on ApiException catch (error) {
      syncMessage = error.message;
      syncError = true;
      notifyListeners();
      return 'ERROR';
    }
  }

  void listenForConnectivity(String matchId) {
    _connectivitySubscription ??= _connectivity.onConnectivityChanged.listen((
      results,
    ) {
      if (results.any((result) => result != ConnectivityResult.none)) {
        unawaited(_automaticSync(matchId));
      }
    });
  }

  void stopListening() {
    _connectivitySubscription?.cancel();
    _connectivitySubscription = null;
  }

  @override
  void dispose() {
    stopListening();
    super.dispose();
  }
}
