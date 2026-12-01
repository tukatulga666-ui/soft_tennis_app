typedef MatchGamePointResult = ({
  int gamesWonTeam1,
  int gamesWonTeam2,
  int pointsTeam1,
  int pointsTeam2,
  String? gameWinner,
  bool matchWon,
});

Map<String, int> matchGamePoints(Object? scoreHistory) {
  if (scoreHistory is! Map) {
    return {'team1Points': 0, 'team2Points': 0};
  }
  final team1Points = scoreHistory['team1Points'];
  final team2Points = scoreHistory['team2Points'];
  if (team1Points is! int ||
      team2Points is! int ||
      team1Points < 0 ||
      team2Points < 0 ||
      team1Points > 4 ||
      team2Points > 4 ||
      (team1Points == 4 && team2Points != 3) ||
      (team2Points == 4 && team1Points != 3)) {
    return {'team1Points': 0, 'team2Points': 0};
  }
  return {'team1Points': team1Points, 'team2Points': team2Points};
}

String matchGamePointLabel({required int points, required int opponentPoints}) {
  if (points == 4 && opponentPoints == 3) return 'Давуу';
  if (points == 3 && opponentPoints == 4) return '40';
  if (points >= 3 && opponentPoints >= 3) return '40';
  return switch (points) {
    0 => '0',
    1 => '15',
    2 => '30',
    _ => '40',
  };
}

MatchGamePointResult awardMatchGamePoint({
  required int gamesWonTeam1,
  required int gamesWonTeam2,
  required int pointsTeam1,
  required int pointsTeam2,
  required int winningGames,
  required bool team1Scored,
}) {
  var nextPointsTeam1 = pointsTeam1 + (team1Scored ? 1 : 0);
  var nextPointsTeam2 = pointsTeam2 + (team1Scored ? 0 : 1);
  String? gameWinner;

  if (pointsTeam1 >= 3 && pointsTeam2 >= 3) {
    if (pointsTeam1 == pointsTeam2) {
      nextPointsTeam1 = team1Scored ? 4 : 3;
      nextPointsTeam2 = team1Scored ? 3 : 4;
    } else if (pointsTeam1 > pointsTeam2) {
      if (team1Scored) {
        gameWinner = 'team1';
      } else {
        nextPointsTeam1 = 3;
        nextPointsTeam2 = 3;
      }
    } else if (team1Scored) {
      nextPointsTeam1 = 3;
      nextPointsTeam2 = 3;
    } else {
      gameWinner = 'team2';
    }
  } else if (nextPointsTeam1 >= 4 && nextPointsTeam1 - nextPointsTeam2 >= 2) {
    gameWinner = 'team1';
  } else if (nextPointsTeam2 >= 4 && nextPointsTeam2 - nextPointsTeam1 >= 2) {
    gameWinner = 'team2';
  }

  var nextGamesWonTeam1 = gamesWonTeam1;
  var nextGamesWonTeam2 = gamesWonTeam2;
  var matchWon = false;
  if (gameWinner != null) {
    nextGamesWonTeam1 += gameWinner == 'team1' ? 1 : 0;
    nextGamesWonTeam2 += gameWinner == 'team2' ? 1 : 0;
    nextPointsTeam1 = 0;
    nextPointsTeam2 = 0;
    matchWon =
        nextGamesWonTeam1 >= winningGames || nextGamesWonTeam2 >= winningGames;
  }

  return (
    gamesWonTeam1: nextGamesWonTeam1,
    gamesWonTeam2: nextGamesWonTeam2,
    pointsTeam1: nextPointsTeam1,
    pointsTeam2: nextPointsTeam2,
    gameWinner: gameWinner,
    matchWon: matchWon,
  );
}
