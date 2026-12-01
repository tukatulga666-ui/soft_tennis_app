import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:soft_tennis_admin/screens/referee_dashboard_screen.dart';
import 'package:soft_tennis_admin/services/api_service.dart';

void main() {
  testWidgets('a newer dashboard refresh wins over a stale response', (
    tester,
  ) async {
    final staleResponse = Completer<List<Map<String, dynamic>>>();
    final latestResponse = Completer<List<Map<String, dynamic>>>();
    var tournamentLoads = 0;
    final router = GoRouter(
      initialLocation: '/referee-dashboard',
      routes: [
        GoRoute(
          path: '/referee-dashboard',
          builder: (context, state) => RefereeDashboardScreen(
            loadTournaments: () {
              tournamentLoads += 1;
              return switch (tournamentLoads) {
                1 => Future.value([
                  {'id': 'initial', 'title': 'Эхний'},
                ]),
                2 => staleResponse.future,
                _ => latestResponse.future,
              };
            },
            loadMatches: (_) async => [],
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    final refresh = tester
        .widgetList<IconButton>(find.byType(IconButton))
        .firstWhere((button) => button.tooltip == 'Шинэчлэх')
        .onPressed!;

    refresh();
    await tester.pump();
    refresh();
    await tester.pump();

    latestResponse.complete([
      {'id': 'latest', 'title': 'Шинэ хуваарь'},
    ]);
    await tester.pumpAndSettle();
    expect(find.text('Шинэ хуваарь'), findsOneWidget);

    staleResponse.complete([
      {'id': 'stale', 'title': 'Хуучин хуваарь'},
    ]);
    await tester.pumpAndSettle();
    expect(find.text('Шинэ хуваарь'), findsOneWidget);
    expect(find.text('Хуучин хуваарь'), findsNothing);
  });

  testWidgets('refresh failure keeps loaded matches and can recover', (
    tester,
  ) async {
    var matchLoads = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: RefereeDashboardScreen(
          loadTournaments: () async => [
            {'id': 'tournament-1', 'title': 'Summer Cup'},
          ],
          loadMatches: (_) async {
            matchLoads += 1;
            if (matchLoads == 2) {
              throw const ApiException('Шинэчлэхэд алдаа гарлаа');
            }
            return [
              {
                'id': 'match-$matchLoads',
                'status': 'PENDING',
                'team1': {'name': 'Team $matchLoads'},
                'team2': {'name': 'Opponent'},
              },
            ];
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Team 1'), findsOneWidget);

    await tester.tap(find.byTooltip('Шинэчлэх'));
    await tester.pumpAndSettle();

    expect(find.text('Шинэчлэхэд алдаа гарлаа'), findsOneWidget);
    expect(find.text('Team 1'), findsOneWidget);

    await tester.tap(find.text('Дахин оролдох'));
    await tester.pumpAndSettle();

    expect(find.text('Team 3'), findsOneWidget);
    expect(find.text('Шинэчлэхэд алдаа гарлаа'), findsNothing);
  });

  testWidgets('unexpected loading errors show retry instead of a spinner', (
    tester,
  ) async {
    final reportedErrors = <FlutterErrorDetails>[];
    final previousErrorHandler = FlutterError.onError;
    FlutterError.onError = reportedErrors.add;
    addTearDown(() => FlutterError.onError = previousErrorHandler);
    var tournamentLoads = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: RefereeDashboardScreen(
          loadTournaments: () async {
            tournamentLoads += 1;
            if (tournamentLoads == 1) throw StateError('unexpected failure');
            return [
              {'id': 'recovered', 'title': 'Дахин ачаалсан тэмцээн'},
            ];
          },
          loadMatches: (_) async => [],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Хуваарийг ачаалж чадсангүй. Дахин оролдоно уу.'),
      findsOneWidget,
    );
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(reportedErrors, hasLength(1));

    await tester.tap(find.text('Дахин оролдох'));
    await tester.pumpAndSettle();
    expect(find.text('Дахин ачаалсан тэмцээн'), findsOneWidget);
  });

  testWidgets('normalizes match status for live counts and next-match label', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RefereeDashboardScreen(
          loadTournaments: () async => [
            {'id': 'tournament-1', 'title': 'Summer Cup'},
          ],
          loadMatches: (_) async => [
            {
              'id': 'match-1',
              'status': ' ongoing ',
              'startTime': '2026-11-20T13:00:00Z',
              'courtNumber': 7,
              'team1': {'name': 'Blue'},
              'team2': {'name': 'Red'},
            },
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('1'), findsNWidgets(2));
    expect(find.text('ШУУД'), findsNWidgets(2));

    await tester.scrollUntilVisible(
      find.text('Blue  vs  Red'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('ШУУД'), findsNWidgets(2));
    expect(find.text('ХҮЛЭЭГДЭЖ БУЙ'), findsNothing);
  });

  testWidgets('skips invalid tournament IDs and removes duplicate IDs', (
    tester,
  ) async {
    final loadedIds = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: RefereeDashboardScreen(
          loadTournaments: () async => [
            {'id': ' tournament-1 ', 'title': 'Summer Cup'},
            {'id': 'tournament-1', 'title': 'Duplicate'},
            {'id': '  ', 'title': 'Invalid'},
            {'id': 42, 'title': 'Unsupported'},
          ],
          loadMatches: (tournamentId) async {
            loadedIds.add(tournamentId);
            return [];
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(loadedIds, ['tournament-1']);
    expect(find.text('Summer Cup'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('match setup entry fits and navigates on a narrow screen', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 800);
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final router = GoRouter(
      initialLocation: '/referee-dashboard',
      routes: [
        GoRoute(
          path: '/referee-dashboard',
          builder: (context, state) => RefereeDashboardScreen(
            loadTournaments: () async => [
              {'id': 'tournament-1', 'title': 'Нарийн дэлгэцийн тест'},
            ],
            loadMatches: (_) async => [],
          ),
        ),
        GoRoute(
          path: '/match-setup',
          builder: (context, state) =>
              const Scaffold(body: Text('Тоглолт тохируулах дэлгэц')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Тоглолт сонгох'), findsOneWidget);

    await tester.tap(find.text('Тоглолт сонгох'));
    await tester.pumpAndSettle();

    expect(find.text('Тоглолт тохируулах дэлгэц'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
