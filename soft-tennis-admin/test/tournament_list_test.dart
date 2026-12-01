import 'package:flutter_test/flutter_test.dart';
import 'package:soft_tennis_admin/screens/tournaments/tournament_list_screen.dart';

void main() {
  const tournaments = [
    {'title': 'Хотын аварга', 'type': 'MENS_SINGLES', 'status': 'UPCOMING'},
    {'title': 'Зуны цом', 'type': 'WOMENS_DOUBLES', 'status': 'ONGOING'},
    {'title': 'Намрын тэмцээн', 'type': 'MENS_SINGLES', 'status': 'COMPLETED'},
  ];

  test('filters tournaments by status', () {
    expect(
      filterTournaments(
        tournaments,
        query: '',
        status: TournamentStatusFilter.ongoing,
      ).map((item) => item['title']),
      ['Зуны цом'],
    );
  });

  test('searches title and type without case sensitivity', () {
    expect(
      filterTournaments(
        tournaments,
        query: 'ЗУНЫ',
        status: TournamentStatusFilter.all,
      ).map((item) => item['title']),
      ['Зуны цом'],
    );
    expect(
      filterTournaments(
        tournaments,
        query: 'womens_doubles',
        status: TournamentStatusFilter.all,
      ).map((item) => item['title']),
      ['Зуны цом'],
    );
  });

  test('combines search with status and handles no matches', () {
    expect(
      filterTournaments(
        tournaments,
        query: 'Хотын',
        status: TournamentStatusFilter.completed,
      ),
      isEmpty,
    );
  });
}
