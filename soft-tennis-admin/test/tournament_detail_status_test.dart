import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soft_tennis_admin/screens/tournaments/tournament_detail_screen.dart';

void main() {
  testWidgets('admin confirms tournament status changes before saving', (
    tester,
  ) async {
    var status = 'UPCOMING';
    final updates = <String>[];

    await tester.pumpWidget(
      MaterialApp(
        home: TournamentDetailScreen(
          tournamentId: 'tournament-1',
          loadTournament: (_) async => _tournament(status),
          loadMatches: (_) async => [],
          readSession: () async => {'role': 'ADMIN'},
          updateTournamentStatus: (_, nextStatus) async {
            updates.add(nextStatus);
            status = nextStatus;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Төлөв өөрчлөх'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Эхлүүлэх'));
    await tester.pumpAndSettle();

    expect(find.text('Тэмцээний төлөв өөрчлөх үү?'), findsOneWidget);
    expect(find.text('Удахгүй → Явагдаж буй'), findsOneWidget);
    expect(updates, isEmpty);

    await tester.tap(find.text('Болих'));
    await tester.pumpAndSettle();
    expect(updates, isEmpty);

    await tester.tap(find.byTooltip('Төлөв өөрчлөх'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Эхлүүлэх'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Төлөв өөрчлөх'));
    await tester.pumpAndSettle();

    expect(updates, ['ONGOING']);
    expect(find.text('ЯВАГДАЖ БУЙ'), findsOneWidget);
  });

  testWidgets('admin cannot submit the already active tournament status', (
    tester,
  ) async {
    var updateCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: TournamentDetailScreen(
          tournamentId: 'tournament-1',
          loadTournament: (_) async => _tournament('UPCOMING'),
          loadMatches: (_) async => [],
          readSession: () async => {'role': 'ADMIN'},
          updateTournamentStatus: (_, _) async {
            updateCount++;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Төлөв өөрчлөх'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Удахгүй'));
    await tester.pumpAndSettle();

    expect(find.text('Тэмцээний төлөв өөрчлөх үү?'), findsNothing);
    expect(updateCount, 0);
  });

  testWidgets('admin manually assigns teams to groups through callback', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final assignments = <(String, List<Map<String, dynamic>>)>[];
    await tester.pumpWidget(
      MaterialApp(
        home: TournamentDetailScreen(
          tournamentId: 'tournament-1',
          loadTournament: (_) async => {
            'id': 'tournament-1',
            'title': 'Туршилтын тэмцээн',
            'status': 'UPCOMING',
            'type': 'MENS_TEAM',
            'maxGames': 7,
            'teams': [
              {'id': 'team-1', 'name': 'Blue'},
              {'id': 'team-2', 'name': 'Red'},
            ],
          },
          loadMatches: (_) async => [],
          readSession: () async => {'role': 'ADMIN'},
          assignTournamentGroups: (tournamentId, groups) async {
            assignments.add((tournamentId, groups));
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Багийг хэсэгт гараар хуваарилах'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Blue • Хэсэг'),
      'A',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Red • Хэсэг'),
      'B',
    );
    await tester.tap(find.text('Хуваарилах'));
    await tester.pumpAndSettle();

    expect(assignments.single.$1, 'tournament-1');
    expect(assignments.single.$2, [
      {
        'name': 'A',
        'teamIds': ['team-1'],
      },
      {
        'name': 'B',
        'teamIds': ['team-2'],
      },
    ]);
  });
}

Map<String, dynamic> _tournament(String status) => {
  'id': 'tournament-1',
  'title': 'Туршилтын тэмцээн',
  'status': status,
  'type': 'MENS_SINGLES',
  'maxGames': 7,
  'teams': <Map<String, dynamic>>[],
};
