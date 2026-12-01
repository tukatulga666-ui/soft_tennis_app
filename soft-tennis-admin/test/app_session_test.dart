import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:soft_tennis_admin/providers/app_session.dart';
import 'package:soft_tennis_admin/services/api_service.dart';

void main() {
  test('session initialization restores authenticated role', () async {
    final result = Completer<Map<String, String>?>();
    final session = AppSession(restoreSession: () => result.future);
    addTearDown(session.dispose);

    final initialization = session.initialize();
    expect(session.initialized, isFalse);
    expect(session.isAuthenticated, isFalse);

    result.complete({
      'token': 'access-token',
      'user_id': 'admin-1',
      'role': 'ADMIN',
    });
    await initialization;

    expect(session.initialized, isTrue);
    expect(session.isAuthenticated, isTrue);
    expect(session.role, 'ADMIN');
    expect(session.initializationError, isNull);
  });

  test(
    'session initialization remains unauthenticated when no session exists',
    () async {
      final session = AppSession(restoreSession: () async => null);
      addTearDown(session.dispose);

      await session.initialize();

      expect(session.initialized, isTrue);
      expect(session.isAuthenticated, isFalse);
      expect(session.role, isNull);
      expect(session.initializationError, isNull);
    },
  );

  test('session initialization exposes API restoration errors', () async {
    final session = AppSession(
      restoreSession: () async => throw const ApiException(
        'Сүлжээнд холбогдож чадсангүй.',
        isNetworkError: true,
      ),
    );
    addTearDown(session.dispose);

    await session.initialize();

    expect(session.initialized, isTrue);
    expect(session.isAuthenticated, isFalse);
    expect(session.initializationError, 'Сүлжээнд холбогдож чадсангүй.');
  });

  test('signed-in session requires a user id and role', () {
    final session = AppSession(restoreSession: () async => null);
    addTearDown(session.dispose);

    expect(
      () => session.signedIn({'userId': 'user-1'}),
      throwsA(isA<ApiException>()),
    );
    expect(session.isAuthenticated, isFalse);
  });
}
