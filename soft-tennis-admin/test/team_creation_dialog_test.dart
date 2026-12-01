import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soft_tennis_admin/screens/tournaments/team_creation_dialog.dart';

void main() {
  test('team member ranges match each supported tournament type', () {
    expect(teamMemberRange('MENS_SINGLES'), (minimum: 1, maximum: 1));
    expect(teamMemberRange('MIXED_DOUBLES'), (minimum: 2, maximum: 2));
    expect(teamMemberRange('WOMENS_TEAM'), (minimum: 3, maximum: 6));
    expect(teamMemberRange('MIXED_TEAM'), (minimum: 6, maximum: 6));
    expect(teamMemberRange('UNKNOWN'), isNull);
  });

  testWidgets('requires the minimum team size before calling the API', (
    tester,
  ) async {
    var createCalls = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showDialog<bool>(
                context: context,
                builder: (context) => TeamCreationDialog(
                  tournamentId: 'tournament-1',
                  tournamentType: 'MENS_DOUBLES',
                  loadUsers: ({search = '', page = 1, pageSize = 100}) async =>
                      _users(),
                  createTeam:
                      ({required tournamentId, required userIds, name}) async {
                        createCalls++;
                        return {};
                      },
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Бат'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Баг үүсгэх'));
    await tester.pumpAndSettle();

    expect(createCalls, 0);
    expect(find.text('Энэ төрөлд 2 гишүүн сонгоно уу.'), findsOneWidget);
  });

  testWidgets('creates a team with selected members and trimmed name', (
    tester,
  ) async {
    Map<String, Object?>? submitted;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showDialog<bool>(
                context: context,
                builder: (context) => TeamCreationDialog(
                  tournamentId: 'tournament-1',
                  tournamentType: 'MENS_SINGLES',
                  loadUsers: ({search = '', page = 1, pageSize = 100}) async =>
                      _users(),
                  createTeam:
                      ({required tournamentId, required userIds, name}) async {
                        submitted = {
                          'tournamentId': tournamentId,
                          'userIds': userIds,
                          'name': name,
                        };
                        return {};
                      },
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Багийн нэр'),
      ' Blue ',
    );
    await tester.tap(find.text('Бат'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Баг үүсгэх'));
    await tester.pumpAndSettle();

    expect(submitted, {
      'tournamentId': 'tournament-1',
      'userIds': ['user-1'],
      'name': 'Blue',
    });
    expect(find.byType(AlertDialog), findsNothing);
  });
}

Map<String, dynamic> _users() => {
  'items': [
    {'id': 'user-1', 'name': 'Бат', 'email': 'bat@example.mn'},
    {'id': 'user-2', 'name': 'Сүрэн', 'email': 'suren@example.mn'},
  ],
  'total': 2,
  'page': 1,
};
