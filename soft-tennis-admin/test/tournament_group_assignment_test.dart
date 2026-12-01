import 'package:flutter_test/flutter_test.dart';
import 'package:soft_tennis_admin/screens/tournaments/tournament_detail_screen.dart';

void main() {
  test('groups teams by their manually entered group names', () {
    expect(
      groupManualTeamAssignments(
        [
          {'id': 'team-1'},
          {'id': 'team-2'},
          {'id': 'team-3'},
        ],
        {'team-1': ' A ', 'team-2': 'B', 'team-3': 'A'},
      ),
      [
        {
          'name': 'A',
          'teamIds': ['team-1', 'team-3'],
        },
        {
          'name': 'B',
          'teamIds': ['team-2'],
        },
      ],
    );
  });

  test('rejects a team without a manually selected group', () {
    expect(
      () => groupManualTeamAssignments(
        [
          {'id': 'team-1'},
          {'id': 'team-2'},
        ],
        {'team-1': 'A'},
      ),
      throwsArgumentError,
    );
  });
}
