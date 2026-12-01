import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:soft_tennis_admin/screens/match/match_setup_screen.dart';
import 'package:soft_tennis_admin/services/api_service.dart';

void main() {
  testWidgets(
    'empty schedule can retry matches without reloading tournaments',
    (tester) async {
      var tournamentLoads = 0;
      var matchLoads = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: MatchSetupScreen(
            loadTournaments: () async {
              tournamentLoads += 1;
              return [
                {'id': 'tournament-1', 'title': 'Summer Cup'},
              ];
            },
            loadMatches: (tournamentId) async {
              expect(tournamentId, 'tournament-1');
              matchLoads += 1;
              return matchLoads == 1
                  ? []
                  : [
                      {
                        'id': 'match-1',
                        'status': 'PENDING',
                        'team1': {'name': 'Blue'},
                        'team2': {'name': 'Red'},
                      },
                    ];
            },
            readSession: () async => {'role': 'REFEREE'},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Тоглолт алга'), findsOneWidget);
      expect(find.text('Summer Cup'), findsOneWidget);

      await tester.tap(find.text('Дахин оролдох'));
      await tester.pumpAndSettle();

      expect(tournamentLoads, 1);
      expect(matchLoads, 2);
      expect(find.text('Blue vs Red'), findsOneWidget);
    },
  );

  testWidgets('retry after match-load API error only retries matches', (
    tester,
  ) async {
    var tournamentLoads = 0;
    var matchLoads = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: MatchSetupScreen(
          loadTournaments: () async {
            tournamentLoads += 1;
            return [
              {'id': 'tournament-1', 'title': 'Summer Cup'},
            ];
          },
          loadMatches: (tournamentId) async {
            expect(tournamentId, 'tournament-1');
            matchLoads += 1;
            if (matchLoads == 1) {
              throw const ApiException('Түр алдаа');
            }
            return [
              {
                'id': 'match-1',
                'status': 'PENDING',
                'team1': {'name': 'Blue'},
                'team2': {'name': 'Red'},
              },
            ];
          },
          readSession: () async => {'role': 'REFEREE'},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Түр алдаа'), findsOneWidget);

    await tester.tap(find.text('Дахин оролдох'));
    await tester.pumpAndSettle();

    expect(tournamentLoads, 1);
    expect(matchLoads, 2);
    expect(find.text('Blue vs Red'), findsOneWidget);
  });

  testWidgets('retry after tournament-load API error reloads tournaments', (
    tester,
  ) async {
    var tournamentLoads = 0;
    var matchLoads = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: MatchSetupScreen(
          loadTournaments: () async {
            tournamentLoads += 1;
            if (tournamentLoads == 1) {
              throw const ApiException('Тэмцээний түр алдаа');
            }
            return [
              {'id': 'tournament-1', 'title': 'Summer Cup'},
            ];
          },
          loadMatches: (tournamentId) async {
            expect(tournamentId, 'tournament-1');
            matchLoads += 1;
            return [
              {
                'id': 'match-1',
                'status': 'PENDING',
                'team1': {'name': 'Blue'},
                'team2': {'name': 'Red'},
              },
            ];
          },
          readSession: () async => {'role': 'REFEREE'},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Тэмцээний түр алдаа'), findsOneWidget);
    expect(matchLoads, 0);

    await tester.tap(find.text('Дахин оролдох'));
    await tester.pumpAndSettle();

    expect(tournamentLoads, 2);
    expect(matchLoads, 1);
    expect(find.text('Blue vs Red'), findsOneWidget);
  });

  testWidgets(
    'unexpected tournament load errors are reported and can be retried',
    (tester) async {
      final reportedErrors = <FlutterErrorDetails>[];
      final previousErrorHandler = FlutterError.onError;
      FlutterError.onError = reportedErrors.add;
      addTearDown(() => FlutterError.onError = previousErrorHandler);
      var tournamentLoads = 0;
      var matchLoads = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: MatchSetupScreen(
            loadTournaments: () async {
              tournamentLoads += 1;
              if (tournamentLoads == 1) {
                throw StateError('unexpected tournament failure');
              }
              return [
                {'id': 'tournament-1', 'title': 'Summer Cup'},
              ];
            },
            loadMatches: (_) async {
              matchLoads += 1;
              return [];
            },
            readSession: () async => {'role': 'REFEREE'},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Хуваарь ачаалж чадсангүй. Дахин оролдоно уу.'),
        findsOneWidget,
      );
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(reportedErrors, hasLength(1));
      expect(matchLoads, 0);

      await tester.tap(find.text('Дахин оролдох'));
      await tester.pumpAndSettle();

      expect(find.text('Summer Cup'), findsOneWidget);
      expect(tournamentLoads, 2);
      expect(matchLoads, 1);
    },
  );

  testWidgets('keeps visible matches and retries matches from refresh error', (
    tester,
  ) async {
    var tournamentLoads = 0;
    var matchLoads = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: MatchSetupScreen(
          loadTournaments: () async {
            tournamentLoads += 1;
            return [
              {'id': 'tournament-1', 'title': 'Summer Cup'},
            ];
          },
          loadMatches: (tournamentId) async {
            expect(tournamentId, 'tournament-1');
            matchLoads += 1;
            if (matchLoads == 2) {
              throw const ApiException('Шинэчлэхэд алдаа гарлаа');
            }
            return [
              {
                'id': 'match-1',
                'status': 'PENDING',
                'team1': {'name': matchLoads == 1 ? 'Blue' : 'Updated Blue'},
                'team2': {'name': 'Red'},
              },
            ];
          },
          readSession: () async => {'role': 'REFEREE'},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Blue vs Red'), findsOneWidget);

    await tester.tap(find.byTooltip('Тэмцээн, хуваарийг шинэчлэх'));
    await tester.pumpAndSettle();

    expect(find.text('Шинэчлэхэд алдаа гарлаа'), findsOneWidget);
    expect(find.text('Blue vs Red'), findsOneWidget);

    await tester.tap(find.text('Дахин оролдох'));
    await tester.pumpAndSettle();

    expect(tournamentLoads, 2);
    expect(matchLoads, 3);
    expect(find.text('Updated Blue vs Red'), findsOneWidget);
    expect(find.text('Шинэчлэхэд алдаа гарлаа'), findsNothing);
  });

  testWidgets('ignores a stale match response after switching tournaments', (
    tester,
  ) async {
    final staleMatches = Completer<List<Map<String, dynamic>>>();
    var tournamentALoads = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: MatchSetupScreen(
          loadTournaments: () async => [
            {'id': 'tournament-a', 'title': 'Tournament A'},
            {'id': 'tournament-b', 'title': 'Tournament B'},
          ],
          loadMatches: (tournamentId) {
            if (tournamentId == 'tournament-a') {
              tournamentALoads += 1;
              if (tournamentALoads == 1) return staleMatches.future;
              return Future.value([
                {
                  'id': 'match-a',
                  'status': 'PENDING',
                  'team1': {'name': 'Team A'},
                  'team2': {'name': 'Opponent A'},
                },
              ]);
            }
            return Future.value([
              {
                'id': 'match-b',
                'status': 'PENDING',
                'team1': {'name': 'Team B'},
                'team2': {'name': 'Opponent B'},
              },
            ]);
          },
          readSession: () async => {'role': 'REFEREE'},
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Tournament B').last);
    await tester.pumpAndSettle();

    expect(find.text('Team B vs Opponent B'), findsOneWidget);

    staleMatches.complete([
      {
        'id': 'stale-match-a',
        'status': 'PENDING',
        'team1': {'name': 'Stale Team A'},
        'team2': {'name': 'Stale Opponent A'},
      },
    ]);
    await tester.pumpAndSettle();

    expect(find.text('Team B vs Opponent B'), findsOneWidget);
    expect(find.text('Stale Team A vs Stale Opponent A'), findsNothing);
  });

  testWidgets('switching tournaments clears search and status filters', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MatchSetupScreen(
          loadTournaments: () async => [
            {'id': 'tournament-a', 'title': 'Tournament A'},
            {'id': 'tournament-b', 'title': 'Tournament B'},
          ],
          loadMatches: (tournamentId) async => [
            {
              'id': 'match-$tournamentId',
              'status': tournamentId == 'tournament-a' ? 'PENDING' : 'ONGOING',
              'team1': {
                'name': tournamentId == 'tournament-a'
                    ? 'Blue Team'
                    : 'Green Team',
              },
              'team2': {'name': 'Opponent'},
            },
          ],
          readSession: () async => {'role': 'REFEREE'},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Blue');
    await tester.tap(find.text('Хүлээгдэж буй (1)'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Tournament B').last);
    await tester.pumpAndSettle();

    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '',
    );
    expect(find.text('Green Team vs Opponent'), findsOneWidget);
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Бүгд (1)'))
          .selected,
      isTrue,
    );
    expect(
      tester
          .widget<ChoiceChip>(
            find.widgetWithText(ChoiceChip, 'Шууд / зөрчил (1)'),
          )
          .selected,
      isFalse,
    );
  });

  testWidgets('clear filters restores matches after an empty search', (
    tester,
  ) async {
    var matchLoads = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: MatchSetupScreen(
          loadTournaments: () async => [
            {'id': 'tournament-1', 'title': 'Summer Cup'},
          ],
          loadMatches: (_) async {
            matchLoads += 1;
            return [
              {
                'id': 'match-1',
                'status': 'PENDING',
                'team1': {'name': 'Blue Team'},
                'team2': {'name': 'Red Team'},
              },
            ];
          },
          readSession: () async => {'role': 'REFEREE'},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'unmatched team');
    await tester.pumpAndSettle();

    expect(find.text('Тоглолт олдсонгүй'), findsOneWidget);
    expect(find.text('Шүүлтүүр арилгах'), findsOneWidget);
    expect(find.text('Дахин оролдох'), findsNothing);
    expect(find.text('Blue Team vs Red Team'), findsNothing);
    expect(matchLoads, 1);

    await tester.tap(find.text('Шүүлтүүр арилгах'));
    await tester.pumpAndSettle();

    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '',
    );
    expect(find.text('Blue Team vs Red Team'), findsOneWidget);
    expect(find.text('Тоглолт олдсонгүй'), findsNothing);
  });

  testWidgets(
    'refresh with existing matches keeps zero-result count accurate',
    (tester) async {
      final refreshedMatches = Completer<List<Map<String, dynamic>>>();
      var matchLoads = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: MatchSetupScreen(
            loadTournaments: () async => [
              {'id': 'tournament-1', 'title': 'Summer Cup'},
            ],
            loadMatches: (_) {
              matchLoads += 1;
              if (matchLoads == 1) {
                return Future.value([
                  {
                    'id': 'match-1',
                    'status': 'PENDING',
                    'team1': {'name': 'Blue Team'},
                    'team2': {'name': 'Red Team'},
                  },
                ]);
              }
              return refreshedMatches.future;
            },
            readSession: () async => {'role': 'REFEREE'},
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'no matching team');
      await tester.pumpAndSettle();
      expect(find.text('0 тоглолт харагдаж байна'), findsOneWidget);

      await tester.tap(find.byTooltip('Тэмцээн, хуваарийг шинэчлэх'));
      await tester.pump();
      await tester.pump();

      expect(find.text('0 тоглолт харагдаж байна'), findsOneWidget);
      expect(find.text('Хуваарь ачаалж байна...'), findsNothing);

      refreshedMatches.complete([
        {
          'id': 'match-1',
          'status': 'PENDING',
          'team1': {'name': 'Blue Team'},
          'team2': {'name': 'Red Team'},
        },
      ]);
      await tester.pumpAndSettle();
    },
  );

  testWidgets('refreshing the same tournament preserves active filters', (
    tester,
  ) async {
    var matchLoads = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: MatchSetupScreen(
          loadTournaments: () async => [
            {'id': 'tournament-1', 'title': 'Summer Cup'},
          ],
          loadMatches: (_) async {
            matchLoads += 1;
            return [
              {
                'id': 'match-$matchLoads',
                'status': 'PENDING',
                'team1': {'name': 'Blue Team'},
                'team2': {'name': 'Red Team'},
              },
              {
                'id': 'ongoing-$matchLoads',
                'status': 'ONGOING',
                'team1': {'name': 'Green Team'},
                'team2': {'name': 'Yellow Team'},
              },
            ];
          },
          readSession: () async => {'role': 'REFEREE'},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Blue');
    await tester.tap(find.text('Хүлээгдэж буй (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Blue Team vs Red Team'), findsOneWidget);

    await tester.tap(find.byTooltip('Тэмцээн, хуваарийг шинэчлэх'));
    await tester.pumpAndSettle();

    expect(matchLoads, 2);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'Blue',
    );
    expect(
      tester
          .widget<ChoiceChip>(
            find.widgetWithText(ChoiceChip, 'Хүлээгдэж буй (1)'),
          )
          .selected,
      isTrue,
    );
    expect(find.text('Blue Team vs Red Team'), findsOneWidget);
    expect(find.text('Green Team vs Yellow Team'), findsNothing);
  });

  testWidgets('clearing search preserves the selected status filter', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MatchSetupScreen(
          loadTournaments: () async => [
            {'id': 'tournament-1', 'title': 'Summer Cup'},
          ],
          loadMatches: (_) async => [
            {
              'id': 'blue-match',
              'status': 'PENDING',
              'team1': {'name': 'Blue Team'},
              'team2': {'name': 'Blue Opponent'},
            },
            {
              'id': 'red-match',
              'status': 'PENDING',
              'team1': {'name': 'Red Team'},
              'team2': {'name': 'Red Opponent'},
            },
            {
              'id': 'live-match',
              'status': 'ONGOING',
              'team1': {'name': 'Blue Live'},
              'team2': {'name': 'Live Opponent'},
            },
          ],
          readSession: () async => {'role': 'REFEREE'},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Хүлээгдэж буй (2)'));
    await tester.enterText(find.byType(TextField), 'Blue');
    await tester.pumpAndSettle();

    expect(find.text('Blue Team vs Blue Opponent'), findsOneWidget);
    expect(find.text('Red Team vs Red Opponent'), findsNothing);

    await tester.tap(find.byTooltip('Хайлтыг арилгах'));
    await tester.pumpAndSettle();

    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '',
    );
    expect(
      tester
          .widget<ChoiceChip>(
            find.widgetWithText(ChoiceChip, 'Хүлээгдэж буй (2)'),
          )
          .selected,
      isTrue,
    );
    expect(find.text('Blue Team vs Blue Opponent'), findsOneWidget);
    expect(find.text('Red Team vs Red Opponent'), findsOneWidget);
    expect(find.text('Blue Live vs Live Opponent'), findsNothing);
  });

  testWidgets('shows loading count while a newly selected schedule loads', (
    tester,
  ) async {
    final tournamentBMatches = Completer<List<Map<String, dynamic>>>();

    await tester.pumpWidget(
      MaterialApp(
        home: MatchSetupScreen(
          loadTournaments: () async => [
            {'id': 'tournament-a', 'title': 'Tournament A'},
            {'id': 'tournament-b', 'title': 'Tournament B'},
          ],
          loadMatches: (tournamentId) {
            if (tournamentId == 'tournament-b') {
              return tournamentBMatches.future;
            }
            return Future.value([
              {
                'id': 'match-a',
                'status': 'PENDING',
                'team1': {'name': 'Team A'},
                'team2': {'name': 'Opponent A'},
              },
            ]);
          },
          readSession: () async => {'role': 'REFEREE'},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Tournament B').last);
    await tester.pump();

    expect(find.text('Хуваарь ачаалж байна...'), findsOneWidget);
    expect(find.text('1 тоглолт харагдаж байна'), findsNothing);

    tournamentBMatches.complete([
      {
        'id': 'match-b',
        'status': 'ONGOING',
        'team1': {'name': 'Team B'},
        'team2': {'name': 'Opponent B'},
      },
    ]);
    await tester.pumpAndSettle();

    expect(find.text('Хуваарь ачаалж байна...'), findsNothing);
    expect(find.text('1 тоглолт харагдаж байна'), findsOneWidget);
  });

  testWidgets('does not load matches for a non-referee session', (
    tester,
  ) async {
    var matchLoads = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: MatchSetupScreen(
          loadTournaments: () async => [
            {'id': 'tournament-1', 'title': 'Summer Cup'},
          ],
          loadMatches: (_) async {
            matchLoads += 1;
            return [];
          },
          readSession: () async => {'role': 'ADMIN'},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Шүүгчийн эрх шаардлагатай'), findsOneWidget);
    expect(find.text('Summer Cup'), findsNothing);
    expect(matchLoads, 0);
  });

  testWidgets(
    'normalized referee role loads matches and null session blocks them',
    (tester) async {
      var matchLoads = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: MatchSetupScreen(
            key: const ValueKey('referee-session'),
            loadTournaments: () async => [
              {'id': 'tournament-1', 'title': 'Summer Cup'},
            ],
            loadMatches: (_) async {
              matchLoads += 1;
              return [];
            },
            readSession: () async => {'role': ' referee '},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(matchLoads, 1);
      expect(find.text('Шүүгчийн эрх шаардлагатай'), findsNothing);
      expect(find.text('Тэмцээн алга'), findsNothing);

      await tester.pumpWidget(
        MaterialApp(
          home: MatchSetupScreen(
            key: const ValueKey('null-session'),
            loadTournaments: () async => [
              {'id': 'tournament-1', 'title': 'Summer Cup'},
            ],
            loadMatches: (_) async => [],
            readSession: () async => null,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(matchLoads, 1);
      expect(find.text('Шүүгчийн эрх шаардлагатай'), findsOneWidget);
    },
  );

  testWidgets('refresh falls back when the selected tournament disappears', (
    tester,
  ) async {
    var tournamentLoads = 0;
    final loadedMatchTournaments = <String>[];

    await tester.pumpWidget(
      MaterialApp(
        home: MatchSetupScreen(
          loadTournaments: () async {
            tournamentLoads += 1;
            return tournamentLoads == 1
                ? [
                    {'id': 'tournament-a', 'title': 'Tournament A'},
                    {'id': 'tournament-b', 'title': 'Tournament B'},
                  ]
                : [
                    {'id': 'tournament-a', 'title': 'Tournament A'},
                  ];
          },
          loadMatches: (tournamentId) async {
            loadedMatchTournaments.add(tournamentId);
            return [
              {
                'id': 'match-$tournamentId',
                'status': tournamentId == 'tournament-a'
                    ? 'PENDING'
                    : 'ONGOING',
                'team1': {
                  'name': tournamentId == 'tournament-a'
                      ? 'Alpha Team'
                      : 'Beta Team',
                },
                'team2': {'name': 'Opponent'},
              },
            ];
          },
          readSession: () async => {'role': 'REFEREE'},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Tournament B').last);
    await tester.pumpAndSettle();
    expect(find.text('Beta Team vs Opponent'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Beta');
    await tester.tap(find.text('Шууд / зөрчил (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Beta Team vs Opponent'), findsOneWidget);

    await tester.tap(find.byTooltip('Тэмцээн, хуваарийг шинэчлэх'));
    await tester.pumpAndSettle();

    expect(tournamentLoads, 2);
    expect(loadedMatchTournaments, [
      'tournament-a',
      'tournament-b',
      'tournament-a',
    ]);
    expect(find.text('Alpha Team vs Opponent'), findsOneWidget);
    expect(find.text('Beta Team vs Opponent'), findsNothing);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '',
    );
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Бүгд (1)'))
          .selected,
      isTrue,
    );
  });

  testWidgets('switching tournaments ignores a pending tournament refresh', (
    tester,
  ) async {
    final pendingTournamentRefresh = Completer<List<Map<String, dynamic>>>();
    var tournamentLoads = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: MatchSetupScreen(
          loadTournaments: () {
            tournamentLoads += 1;
            if (tournamentLoads == 1) {
              return Future.value([
                {'id': 'tournament-a', 'title': 'Tournament A'},
                {'id': 'tournament-b', 'title': 'Tournament B'},
              ]);
            }
            return pendingTournamentRefresh.future;
          },
          loadMatches: (tournamentId) async => [
            {
              'id': 'match-$tournamentId',
              'status': 'PENDING',
              'team1': {'name': 'Team $tournamentId'},
              'team2': {'name': 'Opponent'},
            },
          ],
          readSession: () async => {'role': 'REFEREE'},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Тэмцээн, хуваарийг шинэчлэх'));
    await tester.pump();
    await tester.pump();

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Tournament B').last);
    await tester.pumpAndSettle();
    expect(find.text('Team tournament-b vs Opponent'), findsOneWidget);

    pendingTournamentRefresh.complete([
      {'id': 'tournament-a', 'title': 'Tournament A'},
    ]);
    await tester.pumpAndSettle();

    expect(find.text('Tournament B'), findsOneWidget);
    expect(find.text('Team tournament-b vs Opponent'), findsOneWidget);
    expect(find.text('Team tournament-a vs Opponent'), findsNothing);
  });

  testWidgets('app bar refresh recovers from an empty tournament list', (
    tester,
  ) async {
    var tournamentLoads = 0;
    var matchLoads = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: MatchSetupScreen(
          loadTournaments: () async {
            tournamentLoads += 1;
            if (tournamentLoads == 1) return [];
            return [
              {'id': 'new-tournament', 'title': 'New Tournament'},
            ];
          },
          loadMatches: (_) async {
            matchLoads += 1;
            return [
              {
                'id': 'new-match',
                'status': 'PENDING',
                'team1': {'name': 'New Team'},
                'team2': {'name': 'Opponent'},
              },
            ];
          },
          readSession: () async => {'role': 'REFEREE'},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Тэмцээн алга'), findsOneWidget);
    expect(matchLoads, 0);

    await tester.tap(find.byTooltip('Тэмцээн, хуваарийг шинэчлэх'));
    await tester.pumpAndSettle();

    expect(tournamentLoads, 2);
    expect(matchLoads, 1);
    expect(find.text('New Tournament'), findsOneWidget);
    expect(find.text('New Team vs Opponent'), findsOneWidget);
  });

  testWidgets('tournament refresh error preserves matches and retries all', (
    tester,
  ) async {
    var tournamentLoads = 0;
    var matchLoads = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: MatchSetupScreen(
          loadTournaments: () async {
            tournamentLoads += 1;
            if (tournamentLoads == 2) {
              throw const ApiException('Тэмцээн шинэчлэхэд алдаа гарлаа');
            }
            return [
              {'id': 'tournament-1', 'title': 'Summer Cup'},
            ];
          },
          loadMatches: (_) async {
            matchLoads += 1;
            return [
              {
                'id': 'match-$matchLoads',
                'status': 'PENDING',
                'team1': {'name': 'Team $matchLoads'},
                'team2': {'name': 'Opponent'},
              },
            ];
          },
          readSession: () async => {'role': 'REFEREE'},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Team 1 vs Opponent'), findsOneWidget);

    await tester.tap(find.byTooltip('Тэмцээн, хуваарийг шинэчлэх'));
    await tester.pumpAndSettle();

    expect(find.text('Тэмцээн шинэчлэхэд алдаа гарлаа'), findsOneWidget);
    expect(find.text('Team 1 vs Opponent'), findsOneWidget);

    await tester.tap(find.text('Дахин оролдох'));
    await tester.pumpAndSettle();

    expect(tournamentLoads, 3);
    expect(matchLoads, 2);
    expect(find.text('Team 2 vs Opponent'), findsOneWidget);
    expect(find.text('Тэмцээн шинэчлэхэд алдаа гарлаа'), findsNothing);
  });

  testWidgets('disables app bar refresh while tournament loading is pending', (
    tester,
  ) async {
    final pendingRefresh = Completer<List<Map<String, dynamic>>>();
    var tournamentLoads = 0;
    var matchLoads = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: MatchSetupScreen(
          loadTournaments: () {
            tournamentLoads += 1;
            if (tournamentLoads == 1) {
              return Future.value([
                {'id': 'tournament-1', 'title': 'Summer Cup'},
              ]);
            }
            return pendingRefresh.future;
          },
          loadMatches: (_) async {
            matchLoads += 1;
            return [
              {
                'id': 'match-1',
                'status': 'PENDING',
                'team1': {'name': 'Blue Team'},
                'team2': {'name': 'Red Team'},
              },
            ];
          },
          readSession: () async => {'role': 'REFEREE'},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Тэмцээн, хуваарийг шинэчлэх'));
    await tester.pump();

    final refreshButton = tester.widget<IconButton>(
      find.ancestor(
        of: find.byIcon(Icons.refresh),
        matching: find.byType(IconButton),
      ),
    );
    expect(refreshButton.onPressed, isNull);
    expect(tournamentLoads, 2);

    pendingRefresh.complete([
      {'id': 'tournament-1', 'title': 'Summer Cup'},
    ]);
    await tester.pumpAndSettle();

    expect(matchLoads, 2);
  });

  testWidgets('fits narrow screens with enlarged text', (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      MaterialApp(
        home: MatchSetupScreen(
          loadTournaments: () async => [
            {
              'id': 'tournament-1',
              'title': 'A very long summer tournament title',
            },
          ],
          loadMatches: (_) async => [
            {
              'id': 'match-1',
              'status': 'CONFLICT_PENDING',
              'stage': 'QUARTER_FINAL',
              'courtNumber': 12,
              'startTime': '2026-11-18T10:30:00Z',
              'team1': {'name': 'A very long Blue Falcons team name'},
              'team2': {'name': 'A very long Red Stars team name'},
            },
          ],
          readSession: () async => {'role': 'REFEREE'},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Тоглолт сонгох'), findsOneWidget);
    expect(find.byType(FilledButton), findsOneWidget);
  });

  testWidgets('only actionable match statuses enable the score button', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MatchSetupScreen(
          loadTournaments: () async => [
            {'id': 'tournament-1', 'title': 'Summer Cup'},
          ],
          loadMatches: (_) async => [
            {
              'id': 'live-match',
              'status': 'ONGOING',
              'team1': {'name': 'Live Team'},
              'team2': {'name': 'Opponent'},
            },
            {
              'id': 'finished-match',
              'status': 'FINISHED',
              'gamesWonTeam1': 3,
              'gamesWonTeam2': 2,
              'team1': {'name': 'Finished Team'},
              'team2': {'name': 'Opponent'},
            },
            {
              'id': 'unknown-match',
              'status': 'PAUSED',
              'team1': {'name': 'Paused Team'},
              'team2': {'name': 'Opponent'},
            },
            {
              'status': 'ONGOING',
              'team1': {'name': 'Missing ID Team'},
              'team2': {'name': 'Opponent'},
            },
          ],
          readSession: () async => {'role': 'REFEREE'},
        ),
      ),
    );
    await tester.pumpAndSettle();

    final scoringButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Оноо хөтлөх'),
    );

    await tester.scrollUntilVisible(
      find.text('Тоглолт дууссан'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    final finishedButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Тоглолт дууссан'),
    );

    await tester.scrollUntilVisible(
      find.text('Төлөв тодорхойгүй'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    final unknownButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Төлөв тодорхойгүй'),
    );

    await tester.scrollUntilVisible(
      find.text('ID тодорхойгүй'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    final missingIdButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'ID тодорхойгүй'),
    );

    expect(scoringButton.onPressed, isNotNull);
    expect(finishedButton.onPressed, isNull);
    expect(unknownButton.onPressed, isNull);
    expect(missingIdButton.onPressed, isNull);
  });

  testWidgets('score action navigates with the selected match ID', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/match-setup',
      routes: [
        GoRoute(
          path: '/match-setup',
          builder: (context, state) => MatchSetupScreen(
            loadTournaments: () async => [
              {'id': 'tournament-1', 'title': 'Summer Cup'},
            ],
            loadMatches: (_) async => [
              {
                'id': 'match-123',
                'status': 'ONGOING',
                'team1': {'name': 'Blue Team'},
                'team2': {'name': 'Red Team'},
              },
            ],
            readSession: () async => {'role': 'REFEREE'},
          ),
        ),
        GoRoute(
          path: '/match-score',
          builder: (context, state) =>
              Scaffold(body: Text('Scoring match ${state.extra}')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Оноо хөтлөх'));
    await tester.pumpAndSettle();

    expect(find.text('Scoring match match-123'), findsOneWidget);
  });

  testWidgets('conflict action opens scoring for the conflicted match', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/match-setup',
      routes: [
        GoRoute(
          path: '/match-setup',
          builder: (context, state) => MatchSetupScreen(
            loadTournaments: () async => [
              {'id': 'tournament-1', 'title': 'Summer Cup'},
            ],
            loadMatches: (_) async => [
              {
                'id': 'conflict-123',
                'status': 'CONFLICT_PENDING',
                'team1': {'name': 'Blue Team'},
                'team2': {'name': 'Red Team'},
              },
            ],
            readSession: () async => {'role': 'REFEREE'},
          ),
        ),
        GoRoute(
          path: '/match-score',
          builder: (context, state) =>
              Scaffold(body: Text('Conflict match ${state.extra}')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Зөрчил шалгах'));
    await tester.pumpAndSettle();

    expect(find.text('Conflict match conflict-123'), findsOneWidget);
  });

  testWidgets('submitting search dismisses the keyboard', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MatchSetupScreen(
          loadTournaments: () async => [
            {'id': 'tournament-1', 'title': 'Summer Cup'},
          ],
          loadMatches: (_) async => [
            {
              'id': 'match-1',
              'status': 'PENDING',
              'team1': {'name': 'Blue Team'},
              'team2': {'name': 'Red Team'},
            },
          ],
          readSession: () async => {'role': 'REFEREE'},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Blue');
    await tester.pump();
    expect(tester.testTextInput.isVisible, isTrue);

    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();

    expect(tester.testTextInput.isVisible, isFalse);
    expect(find.text('Blue Team vs Red Team'), findsOneWidget);
  });

  testWidgets('pull to refresh reloads matches and preserves filters', (
    tester,
  ) async {
    var tournamentLoads = 0;
    var matchLoads = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: MatchSetupScreen(
          loadTournaments: () async {
            tournamentLoads += 1;
            return [
              {'id': 'tournament-1', 'title': 'Summer Cup'},
            ];
          },
          loadMatches: (_) async {
            matchLoads += 1;
            return [
              {
                'id': 'match-$matchLoads',
                'status': 'PENDING',
                'team1': {'name': 'Blue Team'},
                'team2': {'name': 'Red Team'},
              },
              {
                'id': 'live-$matchLoads',
                'status': 'ONGOING',
                'team1': {'name': 'Green Team'},
                'team2': {'name': 'Yellow Team'},
              },
            ];
          },
          readSession: () async => {'role': 'REFEREE'},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Blue');
    await tester.tap(find.text('Хүлээгдэж буй (1)'));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView), const Offset(0, 400));
    await tester.pumpAndSettle();

    expect(tournamentLoads, 1);
    expect(matchLoads, 2);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'Blue',
    );
    expect(
      tester
          .widget<ChoiceChip>(
            find.widgetWithText(ChoiceChip, 'Хүлээгдэж буй (1)'),
          )
          .selected,
      isTrue,
    );
    expect(find.text('Blue Team vs Red Team'), findsOneWidget);
    expect(find.text('Green Team vs Yellow Team'), findsNothing);
  });
}
