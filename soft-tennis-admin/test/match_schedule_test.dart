import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soft_tennis_admin/screens/match/match_schedule_screen.dart';
import 'package:soft_tennis_admin/services/api_service.dart';

void main() {
  group('filterScheduleMatches', () {
    final matches = [
      {'id': 'late', 'status': 'PENDING', 'startTime': '2026-11-18T12:00:00Z'},
      {'id': 'conflict', 'status': 'CONFLICT_PENDING'},
      {'id': 'unscheduled', 'status': 'SCHEDULED'},
      {
        'id': 'live',
        'status': 'ONGOING',
        'team1': {'name': 'Blue Falcons'},
        'team2': {'name': 'Red Stars'},
        'stage': 'SEMI_FINAL',
        'courtNumber': 2,
      },
      {'id': 'early', 'status': 'PENDING', 'startTime': '2026-11-18T09:00:00Z'},
      {'id': 'done', 'status': 'COMPLETED'},
    ];

    test('filters by status and sorts active and scheduled matches first', () {
      expect(
        filterScheduleMatches(matches, 'ACTIVE').map((match) => match['id']),
        ['live', 'conflict'],
      );
      expect(
        filterScheduleMatches(matches, 'PENDING').map((match) => match['id']),
        ['early', 'late', 'unscheduled'],
      );
      expect(
        filterScheduleMatches(matches, 'COMPLETED').map((match) => match['id']),
        ['done'],
      );
    });

    test('shows all statuses and leaves the input order untouched', () {
      final result = filterScheduleMatches(matches, 'ALL');

      expect(result.map((match) => match['id']), [
        'live',
        'conflict',
        'early',
        'late',
        'unscheduled',
        'done',
      ]);
      expect(matches.first['id'], 'late');
    });

    test('searches team, localized stage, and court with status filter', () {
      expect(
        filterScheduleMatches(matches, 'ALL', query: 'blue fal').single['id'],
        'live',
      );
      expect(
        filterScheduleMatches(
          matches,
          'ALL',
          query: 'ХАГАС ШИГШЭЭ',
        ).single['id'],
        'live',
      );
      expect(
        filterScheduleMatches(
          matches,
          'ACTIVE',
          query: 'талбай 2',
        ).single['id'],
        'live',
      );
      expect(filterScheduleMatches(matches, 'PENDING', query: 'Blue'), isEmpty);
      expect(
        filterScheduleMatches(matches, 'ALL', query: 'not found'),
        isEmpty,
      );
    });
  });

  group('scheduleMatchScoreLabel', () {
    test('does not present a default zero score as a played result', () {
      expect(
        scheduleMatchScoreLabel({
          'status': 'PENDING',
          'gamesWonTeam1': 0,
          'gamesWonTeam2': 0,
        }),
        'Тоглолт эхлээгүй',
      );
    });

    test('shows scores for active and completed matches', () {
      expect(
        scheduleMatchScoreLabel({
          'status': 'ONGOING',
          'gamesWonTeam1': 2,
          'gamesWonTeam2': 1,
        }),
        '2 : 1',
      );
      expect(
        scheduleMatchScoreLabel({
          'status': 'COMPLETED',
          'gamesWonTeam1': 4,
          'gamesWonTeam2': 3,
        }),
        '4 : 3',
      );
    });
  });

  test('schedule editing is limited to admin pending or scheduled matches', () {
    expect(
      canEditMatchSchedule({
        'id': 'pending',
        'status': 'PENDING',
      }, canManageSchedule: true),
      isTrue,
    );
    expect(
      canEditMatchSchedule({
        'id': 'scheduled',
        'status': 'SCHEDULED',
      }, canManageSchedule: true),
      isTrue,
    );
    for (final status in [
      'ONGOING',
      'COMPLETED',
      'FINISHED',
      'CONFLICT_PENDING',
    ]) {
      expect(
        canEditMatchSchedule({
          'id': 'match',
          'status': status,
        }, canManageSchedule: true),
        isFalse,
      );
    }
    expect(
      canEditMatchSchedule({
        'id': 'pending',
        'status': 'PENDING',
      }, canManageSchedule: false),
      isFalse,
    );
    expect(
      canEditMatchSchedule({'status': 'PENDING'}, canManageSchedule: true),
      isFalse,
    );
  });

  testWidgets(
    'admin creates a pending match from teams in selected tournament',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final created = <String>[];
      var matchLoads = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: MatchScheduleScreen(
            loadTournaments: () async => [
              {
                'id': 'tournament-1',
                'title': 'Хотын аварга',
                'teams': [
                  {'id': 'team-1', 'name': 'Blue'},
                  {'id': 'team-2', 'name': 'Red'},
                ],
              },
            ],
            readSession: () async => {'role': 'ADMIN'},
            loadMatches: (_) async {
              matchLoads++;
              return [];
            },
            createMatch: (tournamentId, team1Id, team2Id) async {
              created.addAll([tournamentId, team1Id, team2Id]);
              return {'id': 'match-1'};
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Тоглолт үүсгэх'), findsOneWidget);
      await tester.tap(find.text('Тоглолт үүсгэх'));
      await tester.pumpAndSettle();
      expect(find.text('Эхний баг'), findsOneWidget);
      expect(find.text('Хоёр дахь баг'), findsOneWidget);

      await tester.tap(find.text('Эхний баг'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Blue').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Хоёр дахь баг'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Red').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Үүсгэх'));
      await tester.pumpAndSettle();

      expect(created, ['tournament-1', 'team-1', 'team-2']);
      expect(matchLoads, 2);
      expect(find.text('Тоглолт үүсгэлээ.'), findsOneWidget);
    },
  );

  testWidgets('opens the requested tournament schedule when provided', (
    tester,
  ) async {
    final loadedTournamentIds = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: MatchScheduleScreen(
          initialTournamentId: 'tournament-2',
          loadTournaments: () async => [
            {'id': 'tournament-1', 'title': 'Эхний тэмцээн', 'teams': []},
            {'id': 'tournament-2', 'title': 'Хоёр дахь тэмцээн', 'teams': []},
          ],
          readSession: () async => {'role': 'ADMIN'},
          loadMatches: (tournamentId) async {
            loadedTournamentIds.add(tournamentId);
            return [];
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(loadedTournamentIds, ['tournament-2']);
    expect(find.text('Хоёр дахь тэмцээн'), findsNWidgets(2));
  });

  testWidgets(
    'explains why match creation is unavailable with fewer than two teams',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MatchScheduleScreen(
            loadTournaments: () async => [
              {
                'id': 'tournament-1',
                'title': 'Хотын аварга',
                'teams': [
                  {'id': 'team-1', 'name': 'Blue'},
                ],
              },
            ],
            readSession: () async => {'role': 'ADMIN'},
            loadMatches: (_) async => [],
            createMatch: (_, _, _) async => throw StateError(
              'createMatch must not be called without two teams',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final createButton = find.widgetWithText(FilledButton, 'Тоглолт үүсгэх');
      expect(tester.widget<FilledButton>(createButton).onPressed, isNull);
      expect(
        find.text(
          'Тоглолт үүсгэхийн тулд энэ тэмцээнд дор хаяж 2 баг бүртгүүлсэн байх шаардлагатай.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('does not create a match when the same team is selected twice', (
    tester,
  ) async {
    final created = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: MatchScheduleScreen(
          loadTournaments: () async => [
            {
              'id': 'tournament-1',
              'title': 'Хотын аварга',
              'teams': [
                {'id': 'team-1', 'name': 'Blue'},
                {'id': 'team-2', 'name': 'Red'},
              ],
            },
          ],
          readSession: () async => {'role': 'ADMIN'},
          loadMatches: (_) async => [],
          createMatch: (tournamentId, team1Id, team2Id) async {
            created.addAll([tournamentId, team1Id, team2Id]);
            return {'id': 'match-1'};
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Тоглолт үүсгэх'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Эхний баг'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Blue').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Хоёр дахь баг'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Blue').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Үүсгэх'));
    await tester.pumpAndSettle();

    expect(created, isEmpty);
    expect(find.byType(AlertDialog), findsOneWidget);
  });

  testWidgets('non-admin users do not see the create-match action', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MatchScheduleScreen(
          loadTournaments: () async => [
            {
              'id': 'tournament-1',
              'title': 'Хотын аварга',
              'teams': [
                {'id': 'team-1', 'name': 'Blue'},
                {'id': 'team-2', 'name': 'Red'},
              ],
            },
          ],
          readSession: () async => {'role': 'REFEREE'},
          loadMatches: (_) async => [],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Тоглолт үүсгэх'), findsNothing);
  });

  testWidgets('schedule card fits a narrow mobile width without overflow', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: MatchScheduleScreen(
          loadTournaments: () async => [
            {'id': 'tournament-1', 'title': 'Хотын аварга', 'teams': []},
          ],
          readSession: () async => {'role': 'ADMIN'},
          loadMatches: (_) async => [
            {'id': 'pending', 'status': 'PENDING'},
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Хуваарь тохируулах'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('admin saves a scheduled court and start time', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final updates = <(String, int, DateTime)>[];
    var matchLoads = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: MatchScheduleScreen(
          loadTournaments: () async => [
            {'id': 'tournament-1', 'title': 'Хотын аварга', 'teams': []},
          ],
          readSession: () async => {'role': 'ADMIN'},
          loadMatches: (_) async {
            matchLoads++;
            return [
              {
                'id': 'match-1',
                'status': 'PENDING',
                'courtNumber': 1,
                'startTime': '2026-11-25T10:30:00',
                'team1': {'name': 'Blue'},
                'team2': {'name': 'Red'},
              },
            ];
          },
          updateMatchSchedule: (matchId, courtNumber, startTime) async {
            updates.add((matchId, courtNumber, startTime));
            return {'id': matchId};
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Хуваарь тохируулах'));
    await tester.tap(find.text('Хуваарь тохируулах'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Талбайн дугаар'),
      '2',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Хадгалах'));
    await tester.pumpAndSettle();

    expect(updates, [('match-1', 2, DateTime(2026, 11, 25, 10, 30))]);
    expect(matchLoads, 2);
    expect(find.text('Тоглолтын хуваарь хадгалагдлаа.'), findsOneWidget);
  });

  testWidgets('saves the date and time selected in the schedule dialog', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final updates = <DateTime>[];
    await tester.pumpWidget(
      MaterialApp(
        home: MatchScheduleScreen(
          loadTournaments: () async => [
            {'id': 'tournament-1', 'title': 'Хотын аварга', 'teams': []},
          ],
          readSession: () async => {'role': 'ADMIN'},
          loadMatches: (_) async => [
            {
              'id': 'match-1',
              'status': 'PENDING',
              'courtNumber': 1,
              'startTime': '2026-11-25T10:30:00',
            },
          ],
          updateMatchSchedule: (_, _, startTime) async {
            updates.add(startTime);
            return {'id': 'match-1'};
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Хуваарь тохируулах'));
    await tester.tap(find.text('Хуваарь тохируулах'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('2026.11.25'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('26'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(find.text('Тоглолтын хуваарь тохируулах'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byIcon(Icons.schedule_outlined),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(TimePickerDialog), findsOneWidget);
    await tester.tap(find.byTooltip('Switch to text input mode'));
    await tester.pumpAndSettle();
    final timeFields = find.descendant(
      of: find.byType(TimePickerDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(timeFields.at(0), '11');
    await tester.enterText(timeFields.at(1), '45');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Хадгалах'));
    await tester.pumpAndSettle();

    expect(updates, [DateTime(2026, 11, 26, 11, 45)]);
  });

  testWidgets('shows schedule conflict errors without reporting success', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final conflictMessage =
        'Энэ цагт талбай эсвэл багийн хуваарь давхцаж байна.';
    var matchLoads = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: MatchScheduleScreen(
          loadTournaments: () async => [
            {'id': 'tournament-1', 'title': 'Хотын аварга', 'teams': []},
          ],
          readSession: () async => {'role': 'ADMIN'},
          loadMatches: (_) async {
            matchLoads++;
            return [
              {
                'id': 'match-1',
                'status': 'PENDING',
                'courtNumber': 1,
                'startTime': '2026-11-25T10:30:00',
              },
            ];
          },
          updateMatchSchedule: (_, _, _) async =>
              throw ApiException(conflictMessage, statusCode: 409),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Хуваарь тохируулах'));
    await tester.tap(find.text('Хуваарь тохируулах'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Хадгалах'));
    await tester.pumpAndSettle();

    expect(find.text(conflictMessage), findsOneWidget);
    expect(find.text('Тоглолтын хуваарь хадгалагдлаа.'), findsNothing);
    expect(matchLoads, 1);
  });
}
