import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soft_tennis_admin/core/navigation/app_router.dart';
import 'package:soft_tennis_admin/core/widgets/adaptive_scaffold.dart';
import 'package:soft_tennis_admin/providers/app_session.dart';
import 'package:soft_tennis_admin/services/api_service.dart';

void main() {
  test('role landing routes and access rules are explicit', () {
    expect(locationForRole('ADMIN'), '/admin-dashboard');
    expect(locationForRole('REFEREE'), '/referee-dashboard');
    expect(locationForRole('USER'), '/home');
    expect(isLocationAllowedForRole('USER', '/schedule'), isTrue);
    expect(isLocationAllowedForRole('USER', '/admin-dashboard'), isFalse);
    expect(isLocationAllowedForRole('REFEREE', '/referee-management'), isFalse);
    expect(isLocationAllowedForRole('REFEREE', '/match-setup'), isTrue);
    expect(isLocationAllowedForRole('ADMIN', '/match-setup'), isFalse);
    expect(isLocationAllowedForRole('ADMIN', '/offline-conflicts'), isTrue);
    expect(isLocationAllowedForRole('ADMIN', '/user-management'), isTrue);
    expect(isLocationAllowedForRole('REFEREE', '/user-management'), isFalse);
  });

  testWidgets('non-admin users are blocked from the admin app', (tester) async {
    final session = AppSession()
      ..signedIn({'userId': 'test-user', 'role': 'USER'});
    final router = createAppRouter(session);
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    expect(
      find.text('Администраторын эрхээр нэвтрэх шаардлагатай.'),
      findsOneWidget,
    );
    expect(find.text('Тавтай морилно уу'), findsNothing);
  });

  testWidgets('session restore error can be retried from the loading screen', (
    tester,
  ) async {
    var attempts = 0;
    final session = AppSession(
      restoreSession: () async {
        attempts++;
        if (attempts == 1) {
          throw const ApiException('Сүлжээнд холбогдож чадсангүй.');
        }
        return null;
      },
    );
    addTearDown(session.dispose);
    await session.initialize();

    final router = createAppRouter(session);
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Сүлжээнд холбогдож чадсангүй.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Дахин оролдох'));
    await tester.pumpAndSettle();

    expect(attempts, 2);
    expect(find.text('Эрх бүхий хэрэглэгчээр нэвтрэх'), findsOneWidget);
  });

  testWidgets('adaptive navigation switches at the responsive breakpoint', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(599, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: AdaptiveScaffold(
          role: 'USER',
          location: '/schedule',
          child: Center(child: Text('Хуваарь')),
        ),
      ),
    );
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);

    tester.view.physicalSize = const Size(600, 844);
    await tester.pump();
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(
      tester.widget<NavigationRail>(find.byType(NavigationRail)).extended,
      isFalse,
    );

    tester.view.physicalSize = const Size(1023, 844);
    await tester.pump();
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(
      tester.widget<NavigationRail>(find.byType(NavigationRail)).extended,
      isFalse,
    );

    tester.view.physicalSize = const Size(1024, 844);
    await tester.pump();
    expect(
      tester.widget<NavigationRail>(find.byType(NavigationRail)).extended,
      isTrue,
    );
  });

  testWidgets('mobile navigation destinations match each role', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Future<void> pumpRole(String role, String location) async {
      await tester.pumpWidget(
        MaterialApp(
          home: AdaptiveScaffold(
            role: role,
            location: location,
            child: const Center(child: Text('Хуудас')),
          ),
        ),
      );
      await tester.pump();
    }

    await pumpRole('USER', '/home');
    expect(find.text('Тэмцээн'), findsOneWidget);
    expect(find.text('Томилгоо'), findsNothing);

    await pumpRole('REFEREE', '/referee-dashboard');
    expect(find.text('Томилгоо'), findsOneWidget);
    expect(find.text('Тэмцээн'), findsNothing);

    await pumpRole('ADMIN', '/admin-dashboard');
    expect(find.text('Тэмцээн'), findsOneWidget);
    expect(find.text('Томилгоо'), findsNothing);
    expect(find.text('Шүүгчид'), findsNothing);
    expect(find.text('Зөрчил'), findsNothing);

    tester.view.physicalSize = const Size(1280, 900);
    await pumpRole('ADMIN', '/admin-dashboard');
    expect(find.text('Шүүгчид'), findsOneWidget);
    expect(find.text('Зөрчил'), findsOneWidget);
    expect(
      tester.widget<NavigationRail>(find.byType(NavigationRail)).extended,
      isTrue,
    );
  });
}
