import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:soft_tennis_admin/screens/admin/admin_dashboard_screen.dart';
import 'package:soft_tennis_admin/services/api_service.dart';

Map<String, dynamic> _dashboardData() => {
  'athleteCount': 8,
  'tournamentCount': 3,
  'matchCount': 12,
  'completedMatchCount': 5,
  'liveMatchCount': 2,
  'conflictCount': 1,
  'todayMatchCount': 4,
  'courtWorkload': [
    {'courtNumber': 1, 'matchCount': 2},
    {'courtNumber': 2, 'matchCount': 3},
  ],
  'tournaments': [
    {
      'id': 'tournament-1',
      'title': 'Хотын аварга',
      'status': 'ONGOING',
      'teamCount': 4,
    },
  ],
  'liveMatches': [
    {
      'id': 'match-1',
      'tournamentId': 'tournament-1',
      'courtNumber': 1,
      'gamesWonTeam1': 2,
      'gamesWonTeam2': 1,
      'team1': {'name': 'Blue'},
      'team2': {'name': 'Red'},
    },
  ],
};

void main() {
  test('admin dashboard metrics use four columns on wide layouts', () {
    expect(adminDashboardMetricColumns(599), 2);
    expect(adminDashboardMetricColumns(999), 2);
    expect(adminDashboardMetricColumns(1000), 4);
    expect(adminDashboardMetricColumns(1280), 4);
  });

  testWidgets('renders dashboard metrics from the API response', (
    tester,
  ) async {
    DateTime? requestedFrom;
    DateTime? requestedUntil;
    await tester.pumpWidget(
      MaterialApp(
        home: AdminDashboardScreen(
          loadDashboard: (from, until) async {
            requestedFrom = from;
            requestedUntil = until;
            return _dashboardData();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(requestedFrom, isNotNull);
    expect(requestedUntil!.difference(requestedFrom!), const Duration(days: 1));
    expect(find.text('3 тэмцээн • 12 тоглолт'), findsOneWidget);
    expect(find.text('8'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -1000));
    await tester.pumpAndSettle();
    expect(find.text('2 : 1'), findsOneWidget);
    expect(find.text('Blue vs Red'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dashboard load errors can be retried', (tester) async {
    var attempts = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: AdminDashboardScreen(
          loadDashboard: (_, _) async {
            attempts++;
            if (attempts == 1) {
              throw const ApiException('Түр алдаа.');
            }
            return _dashboardData();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Самбар ачаалж чадсангүй'), findsOneWidget);
    expect(find.text('Түр алдаа.'), findsOneWidget);
    await tester.tap(find.text('Дахин оролдох'));
    await tester.pumpAndSettle();

    expect(attempts, 2);
    expect(find.text('Самбар ачаалж чадсангүй'), findsNothing);
    await tester.drag(find.byType(ListView), const Offset(0, -1000));
    await tester.pumpAndSettle();
    expect(find.text('Blue vs Red'), findsOneWidget);
  });

  testWidgets('live match opens its tournament schedule', (tester) async {
    final router = GoRouter(
      initialLocation: '/admin-dashboard',
      routes: [
        GoRoute(
          path: '/admin-dashboard',
          builder: (context, state) => AdminDashboardScreen(
            loadDashboard: (_, _) async => _dashboardData(),
          ),
        ),
        GoRoute(
          path: '/schedule',
          builder: (context, state) =>
              Scaffold(body: Text('schedule:${state.extra ?? 'none'}')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -1000));
    await tester.pumpAndSettle();
    expect(find.text('Blue vs Red'), findsOneWidget);
    await tester.tap(find.text('Blue vs Red'));
    await tester.pumpAndSettle();

    expect(find.text('schedule:tournament-1'), findsOneWidget);
  });
}
