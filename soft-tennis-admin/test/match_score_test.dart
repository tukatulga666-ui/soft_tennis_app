import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soft_tennis_admin/screens/match/match_game_score.dart';
import 'package:soft_tennis_admin/screens/match/match_score_screen.dart';

void main() {
  group('match game scoring', () {
    test('converts point counts to tennis labels and advantage', () {
      expect(matchGamePointLabel(points: 0, opponentPoints: 0), '0');
      expect(matchGamePointLabel(points: 1, opponentPoints: 0), '15');
      expect(matchGamePointLabel(points: 2, opponentPoints: 1), '30');
      expect(matchGamePointLabel(points: 3, opponentPoints: 2), '40');
      expect(matchGamePointLabel(points: 3, opponentPoints: 3), '40');
      expect(matchGamePointLabel(points: 4, opponentPoints: 3), 'Давуу');
    });

    test('wins a game on the fourth point before deuce', () {
      final result = awardMatchGamePoint(
        gamesWonTeam1: 1,
        gamesWonTeam2: 2,
        pointsTeam1: 3,
        pointsTeam2: 2,
        winningGames: 4,
        team1Scored: true,
      );

      expect(result.gamesWonTeam1, 2);
      expect(result.gamesWonTeam2, 2);
      expect(result.pointsTeam1, 0);
      expect(result.pointsTeam2, 0);
      expect(result.gameWinner, 'team1');
      expect(result.matchWon, isFalse);
    });

    test('requires two consecutive points from deuce to win a game', () {
      final advantage = awardMatchGamePoint(
        gamesWonTeam1: 0,
        gamesWonTeam2: 0,
        pointsTeam1: 3,
        pointsTeam2: 3,
        winningGames: 4,
        team1Scored: true,
      );
      expect(advantage.pointsTeam1, 4);
      expect(advantage.pointsTeam2, 3);
      expect(advantage.gameWinner, isNull);
      expect(
        matchGamePointLabel(
          points: advantage.pointsTeam1,
          opponentPoints: advantage.pointsTeam2,
        ),
        'Давуу',
      );

      final backToDeuce = awardMatchGamePoint(
        gamesWonTeam1: advantage.gamesWonTeam1,
        gamesWonTeam2: advantage.gamesWonTeam2,
        pointsTeam1: advantage.pointsTeam1,
        pointsTeam2: advantage.pointsTeam2,
        winningGames: 4,
        team1Scored: false,
      );
      expect(backToDeuce.pointsTeam1, 3);
      expect(backToDeuce.pointsTeam2, 3);
      expect(backToDeuce.gameWinner, isNull);

      final secondAdvantage = awardMatchGamePoint(
        gamesWonTeam1: backToDeuce.gamesWonTeam1,
        gamesWonTeam2: backToDeuce.gamesWonTeam2,
        pointsTeam1: backToDeuce.pointsTeam1,
        pointsTeam2: backToDeuce.pointsTeam2,
        winningGames: 4,
        team1Scored: false,
      );
      expect(secondAdvantage.pointsTeam1, 3);
      expect(secondAdvantage.pointsTeam2, 4);
      expect(secondAdvantage.gameWinner, isNull);

      final game = awardMatchGamePoint(
        gamesWonTeam1: secondAdvantage.gamesWonTeam1,
        gamesWonTeam2: secondAdvantage.gamesWonTeam2,
        pointsTeam1: secondAdvantage.pointsTeam1,
        pointsTeam2: secondAdvantage.pointsTeam2,
        winningGames: 4,
        team1Scored: false,
      );
      expect(game.gamesWonTeam2, 1);
      expect(game.pointsTeam1, 0);
      expect(game.pointsTeam2, 0);
    });

    test('identifies when the newly won game also wins the match', () {
      final result = awardMatchGamePoint(
        gamesWonTeam1: 3,
        gamesWonTeam2: 1,
        pointsTeam1: 3,
        pointsTeam2: 0,
        winningGames: 4,
        team1Scored: true,
      );
      expect(result.gamesWonTeam1, 4);
      expect(result.gameWinner, 'team1');
      expect(result.matchWon, isTrue);
    });
  });

  group('matchScoreProgressLabel', () {
    test('shows each team score against the number needed to win', () {
      expect(matchScoreProgressLabel(score: 2, target: 4), '2 / 4 хожил');
      expect(matchScoreProgressLabel(score: 4, target: 4), '4 / 4 хожил');
    });
  });

  group('canRequestMatchFinish', () {
    test('blocks duplicate finish requests while confirmation is open', () {
      expect(
        canRequestMatchFinish(canScore: true, isConfirming: false),
        isTrue,
      );
      expect(
        canRequestMatchFinish(canScore: true, isConfirming: true),
        isFalse,
      );
      expect(
        canRequestMatchFinish(canScore: false, isConfirming: false),
        isFalse,
      );
    });
  });

  group('canStartMatchLookup', () {
    test('blocks lookup while another scoring operation is active', () {
      expect(
        canStartMatchLookup(
          isOpening: false,
          isSaving: false,
          isConfirmingFinish: false,
        ),
        isTrue,
      );
      expect(
        canStartMatchLookup(
          isOpening: true,
          isSaving: false,
          isConfirmingFinish: false,
        ),
        isFalse,
      );
      expect(
        canStartMatchLookup(
          isOpening: false,
          isSaving: true,
          isConfirmingFinish: false,
        ),
        isFalse,
      );
      expect(
        canStartMatchLookup(
          isOpening: false,
          isSaving: false,
          isConfirmingFinish: true,
        ),
        isFalse,
      );
    });
  });

  group('matchSyncStatusLabel', () {
    test('translates queued sync and conflict states', () {
      expect(
        matchSyncStatusLabel(
          isWeb: false,
          isQueued: true,
          queueState: 'QUEUED',
        ),
        'Өөрчлөлт сервертэй синк хийхээр хүлээгдэж байна',
      );
      expect(
        matchSyncStatusLabel(
          isWeb: false,
          isQueued: true,
          queueState: 'CONFLICT_PENDING',
        ),
        'Зөрчил илэрсэн: админы шийдвэр хүлээгдэж байна',
      );
      expect(
        matchSyncStatusLabel(
          isWeb: false,
          isQueued: false,
          queueState: 'SYNCED',
        ),
        'Өөрчлөлт сервертэй синк хийгдсэн',
      );
      expect(
        matchSyncStatusLabel(
          isWeb: false,
          isQueued: false,
          queueState: 'RESOLVED',
        ),
        'Админы шийдвэр сервертэй синк хийгдсэн',
      );
    });

    group('matchSyncMessageColor', () {
      test(
        'uses distinct colors for failures, conflicts, progress, and success',
        () {
          expect(
            matchSyncMessageColor(
              hasError: true,
              hasConflict: false,
              isSyncing: false,
            ),
            Colors.redAccent,
          );
          expect(
            matchSyncMessageColor(
              hasError: false,
              hasConflict: true,
              isSyncing: false,
            ),
            Colors.orangeAccent,
          );
          expect(
            matchSyncMessageColor(
              hasError: false,
              hasConflict: false,
              isSyncing: true,
            ),
            Colors.blueAccent,
          );
          expect(
            matchSyncMessageColor(
              hasError: false,
              hasConflict: false,
              isSyncing: false,
            ),
            const Color(0xFF20C997),
          );
        },
      );
    });

    test('translates match states and explains web storage behavior', () {
      expect(
        matchSyncStatusLabel(
          isWeb: false,
          isQueued: false,
          queueState: 'ONGOING',
        ),
        'Тоглолт үргэлжилж байна',
      );
      expect(
        matchSyncStatusLabel(
          isWeb: false,
          isQueued: false,
          queueState: 'PENDING',
        ),
        'Тоглолт эхлээгүй',
      );
      expect(
        matchSyncStatusLabel(
          isWeb: true,
          isQueued: false,
          queueState: 'ONGOING',
        ),
        'Web хувилбар: онлайн хадгалалт (offline queue ашиглахгүй)',
      );
    });
  });

  group('matchFinishConfirmationText', () {
    test('shows the teams and exact score before confirming completion', () {
      expect(
        matchFinishConfirmationText(
          team1: 'Blue Falcons',
          team2: 'Red Stars',
          score1: 4,
          score2: 2,
        ),
        'Blue Falcons 4 : 2 Red Stars',
      );
    });
  });

  group('isConfirmedMatchScoreCurrent', () {
    test('accepts only the exact score shown in the confirmation', () {
      expect(
        isConfirmedMatchScoreCurrent(
          confirmedScore1: 4,
          confirmedScore2: 2,
          currentScore1: 4,
          currentScore2: 2,
        ),
        isTrue,
      );
      expect(
        isConfirmedMatchScoreCurrent(
          confirmedScore1: 4,
          confirmedScore2: 2,
          currentScore1: 5,
          currentScore2: 2,
        ),
        isFalse,
      );
      expect(
        isConfirmedMatchScoreCurrent(
          confirmedScore1: 4,
          confirmedScore2: 2,
          currentScore1: 2,
          currentScore2: 4,
        ),
        isFalse,
      );
    });
  });

  group('matchIdInputError', () {
    test('requires a non-empty ID after trimming whitespace', () {
      expect(matchIdInputError('  \t '), 'Тоглолтын ID оруулна уу.');
      expect(matchIdInputError(' match-123 '), isNull);
    });
  });

  group('matchScoringContext', () {
    test('shows tournament, translated stage, and court when available', () {
      expect(
        matchScoringContext({
          'tournament': {'title': 'Autumn Cup'},
          'stage': 'SEMI_FINAL',
          'courtNumber': 2,
        }),
        'Autumn Cup • Хагас шигшээ • Талбай 2',
      );
    });

    test('omits unavailable context without showing placeholders', () {
      expect(matchScoringContext({'stage': 'UNKNOWN'}), isEmpty);
      expect(matchScoringContext({'courtNumber': 1}), 'Талбай 1');
    });
  });

  group('canChangeMatchScore', () {
    test('allows increasing from zero and blocks decreasing below zero', () {
      expect(
        canChangeMatchScore(canScore: true, score: 0, increase: true),
        isTrue,
      );
      expect(
        canChangeMatchScore(canScore: true, score: 0, increase: false),
        isFalse,
      );
    });

    test('keeps both score controls disabled when scoring is not allowed', () {
      expect(
        canChangeMatchScore(canScore: false, score: 2, increase: true),
        isFalse,
      );
      expect(
        canChangeMatchScore(canScore: false, score: 2, increase: false),
        isFalse,
      );
    });
  });

  group('canIncreaseMatchScore', () {
    test(
      'allows increases until either side reaches the winning threshold',
      () {
        expect(
          canIncreaseMatchScore(
            canScore: true,
            score1: 3,
            score2: 2,
            maxGames: 7,
          ),
          isTrue,
        );
        expect(
          canIncreaseMatchScore(
            canScore: true,
            score1: 4,
            score2: 2,
            maxGames: 7,
          ),
          isFalse,
        );
        expect(
          canIncreaseMatchScore(
            canScore: true,
            score1: 1,
            score2: 3,
            maxGames: 7,
          ),
          isTrue,
        );
      },
    );

    test('respects scorer permission', () {
      expect(
        canIncreaseMatchScore(
          canScore: false,
          score1: 0,
          score2: 0,
          maxGames: 7,
        ),
        isFalse,
      );
    });
  });

  group('canFinishScoredMatch', () {
    test('requires a non-tied score and winning game threshold', () {
      expect(canFinishScoredMatch(score1: 3, score2: 2, maxGames: 7), isFalse);
      expect(canFinishScoredMatch(score1: 4, score2: 3, maxGames: 7), isTrue);
      expect(canFinishScoredMatch(score1: 2, score2: 3, maxGames: 5), isTrue);
    });

    test('does not allow a tied final score', () {
      expect(canFinishScoredMatch(score1: 4, score2: 4, maxGames: 7), isFalse);
    });
  });
}
