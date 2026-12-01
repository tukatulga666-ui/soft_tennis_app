import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soft_tennis_admin/screens/admin/offline_conflicts_screen.dart';

void main() {
  testWidgets('admin resolves an offline conflict with an explanation', (
    tester,
  ) async {
    final resolutions = <(String, String, String)>[];
    await tester.pumpWidget(
      MaterialApp(
        home: OfflineConflictsScreen(
          loadConflicts: () async => [
            {
              'matchId': 'match-1',
              'scorerId': 'referee-1',
              'match': {
                'id': 'match-1',
                'team1': {'name': 'Blue'},
                'team2': {'name': 'Red'},
              },
              'originalOfflineResult': {
                'gamesWonTeam1': 3,
                'gamesWonTeam2': 1,
                'finished': true,
              },
              'originalServerResult': {
                'gamesWonTeam1': 3,
                'gamesWonTeam2': 2,
                'finished': true,
              },
            },
          ],
          resolveConflict:
              ({
                required matchId,
                required choice,
                required explanation,
              }) async {
                resolutions.add((matchId, choice, explanation));
                return {'matchId': matchId};
              },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Шийдвэрлэх'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сонгох'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField),
      'Server score is authoritative',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Үргэлжлүүлэх'));
    await tester.pumpAndSettle();

    expect(resolutions, [
      ('match-1', 'OFFLINE', 'Server score is authoritative'),
    ]);
    expect(find.text('Conflict шийдвэрлэгдлээ.'), findsOneWidget);
  });
}
