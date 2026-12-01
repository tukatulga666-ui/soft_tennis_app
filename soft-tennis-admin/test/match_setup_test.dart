import 'package:intl/intl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soft_tennis_admin/screens/match/match_setup_screen.dart';

void main() {
  group('selectMatchSetupTournament', () {
    final tournaments = [
      {'id': 'tournament-a'},
      {'id': 'tournament-b'},
    ];

    test('preserves current selection when it is still available', () {
      expect(
        selectMatchSetupTournament(tournaments, 'tournament-b'),
        'tournament-b',
      );
      expect(
        selectMatchSetupTournament(tournaments, ' tournament-b '),
        'tournament-b',
      );
    });

    test('falls back to the first tournament if selection disappeared', () {
      expect(
        selectMatchSetupTournament(tournaments, 'removed-tournament'),
        'tournament-a',
      );
      expect(selectMatchSetupTournament([], 'tournament-a'), isNull);
    });

    test('skips tournaments without a valid string identifier', () {
      expect(
        selectMatchSetupTournament([
          {'id': null},
          {'id': '  '},
          {'id': 42},
          {'id': 'tournament-valid'},
        ], null),
        'tournament-valid',
      );
      expect(
        selectMatchSetupTournament([
          {'id': null},
          {'id': 42},
        ], null),
        isNull,
      );
    });

    test('keeps only the first tournament with each normalized identifier', () {
      final source = [
        {'id': ' tournament-a ', 'title': 'First'},
        {'id': 'tournament-a', 'title': 'Duplicate'},
        {'id': 'tournament-b', 'title': 'Second'},
      ];

      final result = filterMatchSetupTournaments(source);

      expect(result.map((tournament) => tournament['title']), [
        'First',
        'Second',
      ]);
      expect(source.map((tournament) => tournament['title']), [
        'First',
        'Duplicate',
        'Second',
      ]);
      expect(
        () => result.add({'id': 'tournament-c', 'title': 'Third'}),
        throwsUnsupportedError,
      );
    });
  });

  group('isCurrentMatchSetupRequest', () {
    test('accepts only the latest request for the selected tournament', () {
      expect(
        isCurrentMatchSetupRequest(
          requestedTournamentId: 'tournament-a',
          selectedTournamentId: 'tournament-a',
          requestId: 3,
          latestRequestId: 3,
        ),
        isTrue,
      );
      expect(
        isCurrentMatchSetupRequest(
          requestedTournamentId: 'tournament-a',
          selectedTournamentId: 'tournament-b',
          requestId: 3,
          latestRequestId: 3,
        ),
        isFalse,
      );
      expect(
        isCurrentMatchSetupRequest(
          requestedTournamentId: 'tournament-b',
          selectedTournamentId: 'tournament-b',
          requestId: 2,
          latestRequestId: 3,
        ),
        isFalse,
      );
    });
  });

  group('isCurrentTournamentSetupRequest', () {
    test('rejects a stale tournament list response', () {
      expect(
        isCurrentTournamentSetupRequest(requestId: 4, latestRequestId: 4),
        isTrue,
      );
      expect(
        isCurrentTournamentSetupRequest(requestId: 3, latestRequestId: 4),
        isFalse,
      );
    });
  });

  group('matchSetupFilterAfterSelection', () {
    test('selects a filter and clears it when tapped again', () {
      expect(
        matchSetupFilterAfterSelection(
          tappedFilter: 'ACTIVE',
          isSelected: true,
        ),
        'ACTIVE',
      );
      expect(
        matchSetupFilterAfterSelection(
          tappedFilter: 'ACTIVE',
          isSelected: false,
        ),
        'ALL',
      );
    });
  });

  group('filterMatchSetupMatches', () {
    final matches = [
      {
        'id': 'late',
        'status': 'PENDING',
        'startTime': '2026-11-18T12:00:00Z',
        'team1': {'name': 'Blue Falcons'},
      },
      {
        'id': 'done',
        'status': 'COMPLETED',
        'team1': {'name': 'Red Stars'},
      },
      {
        'id': 'conflict',
        'status': 'CONFLICT_PENDING',
        'team2': {'name': 'Green Team'},
        'courtNumber': 2,
      },
      {
        'id': 'live',
        'status': 'ONGOING',
        'startTime': '2026-11-18T10:00:00Z',
        'stage': 'SEMI_FINAL',
      },
      {
        'id': 'early',
        'status': 'SCHEDULED',
        'startTime': '2026-11-18T09:00:00Z',
      },
    ];

    test('prioritizes live and conflict matches, then upcoming matches', () {
      expect(filterMatchSetupMatches(matches).map((match) => match['id']), [
        'live',
        'conflict',
        'early',
        'late',
        'done',
      ]);
    });

    test('keeps source order when matches have equal or missing times', () {
      final matchesWithTiedTimes = [
        {'id': 'missing-first', 'status': 'PENDING'},
        {
          'id': 'same-time-first',
          'status': 'PENDING',
          'startTime': '2026-11-18T10:00:00Z',
        },
        {
          'id': 'same-time-second',
          'status': 'PENDING',
          'startTime': '2026-11-18T10:00:00Z',
        },
        {'id': 'missing-second', 'status': 'PENDING'},
      ];

      expect(
        filterMatchSetupMatches(matchesWithTiedTimes)
            .map((match) => match['id']),
        [
          'same-time-first',
          'same-time-second',
          'missing-first',
          'missing-second',
        ],
      );
    });

    test('sorts a copy and returns an immutable result', () {
      final source = [
        {
          'id': 'later',
          'status': 'PENDING',
          'startTime': '2026-11-18T12:00:00Z',
        },
        {
          'id': 'live',
          'status': 'ONGOING',
          'startTime': '2026-11-18T10:00:00Z',
        },
      ];

      final result = filterMatchSetupMatches(source);

      expect(result.map((match) => match['id']), ['live', 'later']);
      expect(source.map((match) => match['id']), ['later', 'live']);
      expect(
        () => result.add({'id': 'new', 'status': 'PENDING'}),
        throwsUnsupportedError,
      );
    });

    test('combines status and case-insensitive team search', () {
      expect(
        filterMatchSetupMatches(
          matches,
          statusFilter: 'PENDING',
          query: 'BLUE fal',
        ).map((match) => match['id']),
        ['late'],
      );
      expect(
        filterMatchSetupMatches(
          matches,
          statusFilter: 'ACTIVE',
          query: 'green',
        ).map((match) => match['id']),
        ['conflict'],
      );
      expect(
        filterMatchSetupMatches(
          matches,
          statusFilter: 'COMPLETED',
          query: 'blue',
        ),
        isEmpty,
      );
    });

    test('treats a whitespace-only query as an empty search', () {
      expect(
        filterMatchSetupMatches(
          matches,
          query: '   ',
        ).map((match) => match['id']),
        ['live', 'conflict', 'early', 'late', 'done'],
      );
    });

    test('searches by stage and court', () {
      expect(
        filterMatchSetupMatches(matches, query: 'хагас шигшээ').single['id'],
        'live',
      );
      expect(
        filterMatchSetupMatches(matches, query: 'талбай 2').single['id'],
        'conflict',
      );
      expect(
        filterMatchSetupMatches(matches, query: '2').single['id'],
        'conflict',
      );
      expect(
        filterMatchSetupMatches([
          {'id': 'court-a', 'courtNumber': 2},
          {'id': 'court-b', 'courtNumber': 12},
          {'id': 'court-c', 'courtNumber': 20},
          {'id': 'match-2', 'courtNumber': 7},
          {
            'id': 'team-match',
            'courtNumber': 8,
            'team1': {'name': 'Team 2'},
          },
          {
            'id': 'time-match',
            'courtNumber': 9,
            'startTime': '2026-11-18T20:00:00Z',
          },
        ], query: '2').map((match) => match['id']),
        ['court-a', 'match-2', 'team-match'],
      );
    });

    test('numeric search matches exact court numbers, not time fragments', () {
      final matchesWithNumericFields = [
        {'id': 'exact-court', 'status': 'PENDING', 'courtNumber': 2},
        {'id': 'partial-court-a', 'status': 'PENDING', 'courtNumber': 12},
        {'id': 'partial-court-b', 'status': 'PENDING', 'courtNumber': 20},
        {
          'id': 'time-only',
          'status': 'PENDING',
          'courtNumber': 9,
          'startTime': '2026-11-18T20:00:00Z',
        },
      ];

      expect(
        filterMatchSetupMatches(
          matchesWithNumericFields,
          query: '2',
        ).map((match) => match['id']),
        ['exact-court'],
      );
    });

    test('searches by match identifier', () {
      expect(
        filterMatchSetupMatches([
          {'id': 'match-abc-123', 'status': 'PENDING'},
        ], query: 'abc-123').single['id'],
        'match-abc-123',
      );
    });

    test('searches by translated and raw match status', () {
      expect(
        filterMatchSetupMatches(matches, query: 'зөрчил').single['id'],
        'conflict',
      );
      expect(
        filterMatchSetupMatches(matches, query: 'completed').single['id'],
        'done',
      );
    });

    test('normalizes surrounding whitespace in status filters', () {
      final match = {'id': 'spaced-live', 'status': ' ONGOING '};

      expect(
        filterMatchSetupMatches([match], statusFilter: 'ACTIVE').single['id'],
        'spaced-live',
      );
      expect(
        filterMatchSetupMatches([match], statusFilter: ' active ').single['id'],
        'spaced-live',
      );
    });

    test('treats FINISHED as completed in status filters and sorting', () {
      final matchesWithFinishedStatus = [
        {
          'id': 'finished-later',
          'status': 'FINISHED',
          'startTime': '2026-11-18T12:00:00Z',
        },
        {
          'id': 'completed-earlier',
          'status': 'COMPLETED',
          'startTime': '2026-11-18T10:00:00Z',
        },
        {'id': 'pending', 'status': 'PENDING'},
      ];

      expect(
        filterMatchSetupMatches(
          matchesWithFinishedStatus,
          statusFilter: 'COMPLETED',
        ).map((match) => match['id']),
        ['completed-earlier', 'finished-later'],
      );
      expect(
        filterMatchSetupMatches(matchesWithFinishedStatus)
            .map((match) => match['id']),
        ['pending', 'completed-earlier', 'finished-later'],
      );
    });

    test('searches by the displayed scheduled time', () {
      final scheduledMatch = {
        'id': 'scheduled',
        'status': 'PENDING',
        'startTime': '2026-11-18T10:30:00Z',
      };
      final displayedTime = matchSetupTimeLabel(scheduledMatch['startTime']);

      expect(
        filterMatchSetupMatches([scheduledMatch], query: displayedTime).single,
        scheduledMatch,
      );
    });
  });

  group('match setup labels', () {
    test('translates known match statuses and preserves unknown ones', () {
      expect(matchSetupStatusLabel('ONGOING'), 'ШУУД');
      expect(matchSetupStatusLabel('CONFLICT_PENDING'), 'ЗӨРЧИЛ');
      expect(matchSetupStatusLabel('FINISHED'), 'ДУУССАН');
      expect(matchSetupStatusLabel('SCHEDULED'), 'ХҮЛЭЭЖ БУЙ');
      expect(matchSetupStatusLabel('PAUSED'), 'PAUSED');
      expect(matchSetupStatusLabel(null), 'ТОДОРХОЙГҮЙ');
      expect(matchSetupStatusLabel(' ongoing '), 'ШУУД');
      expect(matchSetupStatusLabel(' paused '), 'paused');
    });

    test('translates known stages and preserves unknown ones', () {
      expect(matchSetupStageLabel('GROUP'), 'Хэсгийн шат');
      expect(matchSetupStageLabel('PLAYOFF'), 'Хасагдах шат');
      expect(matchSetupStageLabel('SEMI_FINAL'), 'Хагас шигшээ');
      expect(matchSetupStageLabel('QUARTER_FINAL'), 'Шөвгийн найм');
      expect(matchSetupStageLabel('FINAL'), 'Шигшээ');
      expect(matchSetupStageLabel('semi_final'), 'Хагас шигшээ');
      expect(matchSetupStageLabel(' semi_final '), 'Хагас шигшээ');
      expect(matchSetupStageLabel('BRONZE'), 'BRONZE');
      expect(matchSetupStageLabel('bronze'), 'bronze');
      expect(matchSetupStageLabel(null), 'Шат тодорхойгүй');
      expect(matchSetupStageLabel(''), 'Шат тодорхойгүй');
      expect(matchSetupStageLabel('   '), 'Шат тодорхойгүй');
    });
  });

  group('matchSetupTeamName', () {
    test('uses a trimmed name or a fallback for missing team data', () {
      expect(
        matchSetupTeamName({'name': ' Blue Falcons '}, 'Баг 1'),
        'Blue Falcons',
      );
      expect(matchSetupTeamName({'name': '  '}, 'Баг 1'), 'Баг 1');
      expect(matchSetupTeamName(null, 'Баг 1'), 'Баг 1');
      expect(matchSetupTeamName('invalid team', 'Баг 1'), 'Баг 1');
      expect(matchSetupTeamName({'name': 42}, 'Баг 1'), 'Баг 1');
      expect(matchSetupTeamName({'name': true}, 'Баг 1'), 'Баг 1');
      expect(matchSetupTeamName({'name': null}, 'Баг 1'), 'Баг 1');
    });
  });

  group('matchSetupMatchId', () {
    test('trims usable identifiers and rejects empty values', () {
      expect(matchSetupMatchId(' match-1 '), 'match-1');
      expect(matchSetupMatchId('  '), isNull);
      expect(matchSetupMatchId(null), isNull);
      expect(matchSetupMatchId(42), isNull);
      expect(matchSetupMatchId({'id': 'match-1'}), isNull);
    });
  });

  group('matchSetupTournamentTitle', () {
    test('trims a title and labels missing or blank names', () {
      expect(matchSetupTournamentTitle('  Summer Cup  '), 'Summer Cup');
      expect(matchSetupTournamentTitle(null), 'Нэргүй тэмцээн');
      expect(matchSetupTournamentTitle('  '), 'Нэргүй тэмцээн');
      expect(matchSetupTournamentTitle(42), 'Нэргүй тэмцээн');
      expect(matchSetupTournamentTitle({'title': 'Cup'}), 'Нэргүй тэмцээн');
      expect(matchSetupTournamentTitle(true), 'Нэргүй тэмцээн');
    });
  });

  group('matchSetupIsRefereeRole', () {
    test('accepts only normalized referee sessions', () {
      expect(matchSetupIsRefereeRole({'role': 'REFEREE'}), isTrue);
      expect(matchSetupIsRefereeRole({'role': ' referee '}), isTrue);
      expect(matchSetupIsRefereeRole({'role': 'ADMIN'}), isFalse);
      expect(matchSetupIsRefereeRole({'role': ''}), isFalse);
      expect(matchSetupIsRefereeRole(null), isFalse);
    });
  });

  group('matchSetupVisibleCountLabel', () {
    test('distinguishes an empty loading state from a zero-result state', () {
      expect(
        matchSetupVisibleCountLabel(0, isLoading: true),
        'Хуваарь ачаалж байна...',
      );
      expect(
        matchSetupVisibleCountLabel(0, isLoading: false),
        '0 тоглолт харагдаж байна',
      );
      expect(
        matchSetupVisibleCountLabel(3, isLoading: true),
        '3 тоглолт харагдаж байна',
      );
    });
  });

  group('match setup status actions', () {
    test('recognizes finished and conflict states case-insensitively', () {
      expect(matchSetupIsFinished('COMPLETED'), isTrue);
      expect(matchSetupIsFinished('finished'), isTrue);
      expect(matchSetupIsFinished(' finished '), isTrue);
      expect(matchSetupIsFinished('ONGOING'), isFalse);
      expect(matchSetupHasConflict('CONFLICT_PENDING'), isTrue);
      expect(matchSetupHasConflict('conflict_pending'), isTrue);
      expect(matchSetupHasConflict(' conflict_pending '), isTrue);
      expect(matchSetupHasConflict('PENDING'), isFalse);
    });

    test('allows scoring only for supported actionable states', () {
      expect(matchSetupCanScore('PENDING'), isTrue);
      expect(matchSetupCanScore('scheduled'), isTrue);
      expect(matchSetupCanScore(' ONGOING '), isTrue);
      expect(matchSetupCanScore('CONFLICT_PENDING'), isTrue);
      expect(matchSetupCanScore('COMPLETED'), isFalse);
      expect(matchSetupCanScore('PAUSED'), isFalse);
      expect(matchSetupCanScore(null), isFalse);
    });

    test('explains why scoring is unavailable', () {
      expect(
        matchSetupActionLabel(status: 'PENDING', hasValidMatchId: true),
        'Оноо хөтлөх',
      );
      expect(
        matchSetupActionLabel(status: 'ONGOING', hasValidMatchId: true),
        'Оноо хөтлөх',
      );
      expect(
        matchSetupActionLabel(status: ' scheduled ', hasValidMatchId: true),
        'Оноо хөтлөх',
      );
      expect(
        matchSetupActionLabel(status: 'PENDING', hasValidMatchId: false),
        'ID тодорхойгүй',
      );
      expect(
        matchSetupActionLabel(
          status: 'CONFLICT_PENDING',
          hasValidMatchId: false,
        ),
        'ID тодорхойгүй',
      );
      expect(
        matchSetupActionLabel(status: 'PAUSED', hasValidMatchId: true),
        'Төлөв тодорхойгүй',
      );
      expect(
        matchSetupActionLabel(
          status: 'CONFLICT_PENDING',
          hasValidMatchId: true,
        ),
        'Зөрчил шалгах',
      );
      expect(
        matchSetupActionLabel(status: ' finished ', hasValidMatchId: false),
        'Тоглолт дууссан',
      );
      expect(
        matchSetupActionLabel(status: ' FINISHED ', hasValidMatchId: true),
        'Тоглолт дууссан',
      );
    });
  });

  group('matchSetupScoreLabel', () {
    test('shows scores only after a match has started', () {
      expect(
        matchSetupScoreLabel({
          'status': 'PENDING',
          'gamesWonTeam1': 0,
          'gamesWonTeam2': 0,
        }),
        'Тоглолт эхлээгүй',
      );
      expect(
        matchSetupScoreLabel({
          'status': 'ONGOING',
          'gamesWonTeam1': 2,
          'gamesWonTeam2': 1,
        }),
        '2 : 1',
      );
      expect(
        matchSetupScoreLabel({
          'status': ' ongoing ',
          'gamesWonTeam1': 2,
          'gamesWonTeam2': 1,
        }),
        '2 : 1',
      );
      expect(
        matchSetupScoreLabel({
          'status': 'CONFLICT_PENDING',
          'gamesWonTeam1': 3,
          'gamesWonTeam2': 2,
        }),
        '3 : 2',
      );
      expect(
        matchSetupScoreLabel({
          'status': 'COMPLETED',
          'gamesWonTeam1': 4,
          'gamesWonTeam2': 1,
        }),
        '4 : 1',
      );
      expect(
        matchSetupScoreLabel({
          'status': 'finished',
          'gamesWonTeam1': 1,
          'gamesWonTeam2': 4,
        }),
        '1 : 4',
      );
      expect(
        matchSetupScoreLabel({
          'status': 'ONGOING',
          'gamesWonTeam1': '2',
          'gamesWonTeam2': 1,
        }),
        'Оноо тодорхойгүй',
      );
      expect(
        matchSetupScoreLabel({
          'status': 'ONGOING',
          'gamesWonTeam1': -1,
          'gamesWonTeam2': 1,
        }),
        'Оноо тодорхойгүй',
      );
      expect(
        matchSetupScoreLabel({
          'status': 'ONGOING',
          'gamesWonTeam1': 2,
          'gamesWonTeam2': null,
        }),
        'Оноо тодорхойгүй',
      );
      expect(
        matchSetupScoreLabel({
          'status': 'ONGOING',
          'gamesWonTeam1': 0,
          'gamesWonTeam2': 0,
        }),
        '0 : 0',
      );
      expect(
        matchSetupScoreLabel({
          'status': 'ONGOING',
          'gamesWonTeam1': 2.0,
          'gamesWonTeam2': 1,
        }),
        'Оноо тодорхойгүй',
      );
    });
  });

  group('matchSetupTimeLabel', () {
    test('formats a valid timestamp in local time', () {
      final expected = DateFormat('MM.dd • HH:mm')
          .format(DateTime.parse('2026-11-18T10:30:00Z').toLocal());

      expect(matchSetupTimeLabel('2026-11-18T10:30:00Z'), expected);
    });

    test('trims timestamp strings and handles explicit timezone offsets', () {
      final offsetExpected = DateFormat('MM.dd • HH:mm')
          .format(DateTime.parse('2026-11-18T10:30:00+08:00').toLocal());

      expect(
        matchSetupTimeLabel(' 2026-11-18T10:30:00Z '),
        matchSetupTimeLabel('2026-11-18T10:30:00Z'),
      );
      expect(matchSetupTimeLabel('2026-11-18T10:30:00+08:00'), offsetExpected);
    });

    test('shows an explicit label when time is missing or invalid', () {
      expect(matchSetupTimeLabel(null), 'Цаг товлоогүй');
      expect(matchSetupTimeLabel('not-a-date'), 'Цаг товлоогүй');
      expect(matchSetupTimeLabel('  '), 'Цаг товлоогүй');
      expect(matchSetupTimeLabel(123), 'Цаг товлоогүй');
    });
  });
}
