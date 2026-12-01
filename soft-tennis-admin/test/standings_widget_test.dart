import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soft_tennis_admin/screens/standings/standings_screen.dart';

void main() {
  test('completed matches determine wins and game difference', () {
    final rows = calculateTeamStandings(
      [
        {'id': 'team-1', 'name': 'Blue', 'groupName': 'A'},
        {'id': 'team-2', 'name': 'Red', 'groupName': 'A'},
        {'id': 'team-3', 'name': 'Green', 'groupName': 'B'},
      ],
      [
        {
          'status': 'COMPLETED',
          'team1Id': 'team-1',
          'team2Id': 'team-2',
          'gamesWonTeam1': 3,
          'gamesWonTeam2': 1,
        },
        {
          'status': 'ONGOING',
          'team1Id': 'team-1',
          'team2Id': 'team-3',
          'gamesWonTeam1': 3,
          'gamesWonTeam2': 0,
        },
      ],
    );

    expect(rows[0]['id'], 'team-1');
    expect(rows[0]['played'], 1);
    expect(rows[0]['won'], 1);
    expect(rows[0]['lost'], 0);
    expect(rows[0]['gamesWon'], 3);
    expect(rows[0]['gamesLost'], 1);
    expect(rows[1]['id'], 'team-3');
    expect(rows[2]['id'], 'team-2');
  });

  testWidgets('standings tournament dropdown fits narrow enlarged layout', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 800);
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      MaterialApp(
        home: StandingsScreen(
          loadTournaments: () async => [
            {
              'id': 'tournament-1',
              'title': 'A very long summer soft tennis tournament title',
            },
          ],
          loadTournament: (_) async => {
            'teams': [
              {'id': 'team-1', 'name': 'A very long team name'},
            ],
          },
          loadStandings: (_) async => [],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(DropdownButtonFormField<String>), findsOneWidget);
  });
}
