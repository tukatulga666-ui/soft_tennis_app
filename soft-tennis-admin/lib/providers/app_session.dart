import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../services/api_service.dart';

String locationForRole(String? role) => switch (role) {
  'ADMIN' => '/admin-dashboard',
  'REFEREE' => '/referee-dashboard',
  'USER' => '/home',
  null => '/login',
  _ => '/forbidden',
};

typedef SessionRestorer = Future<Map<String, String>?> Function();

class AppSession extends ChangeNotifier {
  AppSession({SessionRestorer? restoreSession})
    : _restoreSession = restoreSession ?? ApiService.instance.restoreSession;

  static final AppSession instance = AppSession();

  final SessionRestorer _restoreSession;
  Map<String, String>? _session;
  String? _initializationError;
  bool _initialized = false;

  bool get initialized => _initialized;
  bool get isAuthenticated => _session != null;
  String? get role => _session?['role'];
  String? get initializationError => _initializationError;

  Future<void> initialize() async {
    _initialized = false;
    _initializationError = null;
    notifyListeners();
    try {
      _session = await _restoreSession();
    } on ApiException catch (error) {
      _session = null;
      _initializationError = error.message;
    } finally {
      _initialized = true;
      notifyListeners();
    }
  }

  void signedIn(Map<String, dynamic> session) {
    final userId = session['userId'];
    final role = session['role'];
    if (userId is! String || role is! String) {
      throw const ApiException('Нэвтрэлтийн мэдээлэл дутуу байна.');
    }
    _session = {'user_id': userId, 'role': role};
    _initializationError = null;
    _initialized = true;
    notifyListeners();
  }

  void signedOut() {
    _session = null;
    _initializationError = null;
    _initialized = true;
    notifyListeners();
  }
}

Future<void> logoutAndNavigate(BuildContext context) async {
  try {
    await ApiService.instance.logout();
  } on ApiException catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    }
  } finally {
    AppSession.instance.signedOut();
    if (context.mounted) context.go('/login');
  }
}
