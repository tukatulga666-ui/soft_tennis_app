import 'package:flutter_test/flutter_test.dart';
import 'package:soft_tennis_admin/screens/referee_dashboard_screen.dart';

void main() {
  group('referee dashboard tournament helpers', () {
    test('accepts only non-empty string identifiers and trims them', () {
      expect(refereeDashboardTournamentId(' tournament-1 '), 'tournament-1');
      expect(refereeDashboardTournamentId('  '), isNull);
      expect(refereeDashboardTournamentId(42), isNull);
      expect(refereeDashboardTournamentId(null), isNull);
    });

    test('uses a visible fallback for missing or blank tournament names', () {
      expect(refereeDashboardTournamentName(' Summer Cup '), 'Summer Cup');
      expect(refereeDashboardTournamentName('  '), 'Тэмцээний хуваарь');
      expect(refereeDashboardTournamentName(null), 'Тэмцээний хуваарь');
    });
  });

  group('selectRefereeDashboardNextMatch', () {
    test('prioritizes the earliest ongoing match over scheduled matches', () {
      final matches = [
        {
          'id': 'pending',
          'status': 'PENDING',
          'startTime': '2026-11-20T08:00:00Z',
        },
        {
          'id': 'ongoing-later',
          'status': 'ONGOING',
          'startTime': '2026-11-20T12:00:00Z',
        },
        {
          'id': 'ongoing-earlier',
          'status': 'ONGOING',
          'startTime': '2026-11-20T09:00:00Z',
        },
      ];

      expect(
        selectRefereeDashboardNextMatch(matches)?['id'],
        'ongoing-earlier',
      );
    });

    test('selects the earliest pending match and puts invalid times last', () {
      final matches = [
        {'id': 'invalid', 'status': 'SCHEDULED', 'startTime': 'not-a-date'},
        {
          'id': 'late',
          'status': 'PENDING',
          'startTime': '2026-11-20T12:00:00Z',
        },
        {
          'id': 'early',
          'status': 'PENDING',
          'startTime': '2026-11-20T09:00:00Z',
        },
      ];

      expect(selectRefereeDashboardNextMatch(matches)?['id'], 'early');
    });

    test('returns null when no actionable match is available', () {
      expect(
        selectRefereeDashboardNextMatch([
          {'id': 'done', 'status': 'COMPLETED'},
          {'id': 'conflict', 'status': 'CONFLICT_PENDING'},
        ]),
        isNull,
      );
    });
  });
}
