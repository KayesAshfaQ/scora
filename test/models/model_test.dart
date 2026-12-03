import 'package:flutter_test/flutter_test.dart';
import 'package:scora/app/core/models/models.dart';

void main() {
  group('Core Models', () {
    test('MatchStatus.fromString parses API statuses and flags', () {
      expect(MatchStatus.fromString('IN_PLAY').isLive, isTrue);
      expect(MatchStatus.fromString('PAUSED').isLive, isTrue);
      expect(MatchStatus.fromString('EXTRA_TIME').isLive, isTrue);
      expect(MatchStatus.fromString('PENALTY_SHOOTOUT').isLive, isTrue);
      expect(MatchStatus.fromString('FINISHED').isFinished, isTrue);
      expect(MatchStatus.fromString('FINISHED').isLive, isFalse);
      expect(MatchStatus.fromString('TIMED'), equals(MatchStatus.timed));
      expect(MatchStatus.fromString('POSTPONED'), equals(MatchStatus.postponed));
    });

    test('TeamBrief displayName and badgeCode resolve cleanly', () {
      const ars = TeamBrief(
        id: 57,
        name: 'Arsenal FC',
        shortName: 'Arsenal',
        tla: 'ARS',
      );
      expect(ars.displayName, equals('Arsenal'));
      expect(ars.badgeCode, equals('ARS'));

      const fallback = TeamBrief(id: 99, name: 'Real Madrid CF');
      expect(fallback.badgeCode, equals('RMC'));
    });

    test('MatchModel.fromJson and copyWith work as expected', () {
      final match = MatchModel.fromJson({
        'id': 101,
        'competition': {
          'id': 2021,
          'name': 'Premier League',
          'code': 'PL',
        },
        'utcDate': '2026-12-03T15:00:00Z',
        'status': 'IN_PLAY',
        'minute': 67,
        'homeTeam': {'id': 57, 'name': 'Arsenal FC', 'shortName': 'Arsenal', 'tla': 'ARS'},
        'awayTeam': {'id': 61, 'name': 'Chelsea FC', 'shortName': 'Chelsea', 'tla': 'CHE'},
        'score': {
          'fullTime': {'home': 2, 'away': 1},
          'halfTime': {'home': 1, 'away': 0},
        },
      });

      expect(match.score.displayScore(isLive: true), equals('2 - 1'));
      expect(match.status.isLive, isTrue);

      final updated = match.copyWith(
        minute: 68,
        score: match.score.copyWith(
          fullTime: match.score.fullTime.copyWith(home: 3),
        ),
      );
      expect(updated.minute, equals(68));
      expect(updated.score.displayScore(), equals('3 - 1'));
      expect(match.score.displayScore(), equals('2 - 1'));
    });

    test('StandingTable.fromJson parses table entries', () {
      final table = StandingTable.fromJson({
        'stage': 'REGULAR_SEASON',
        'type': 'TOTAL',
        'table': [
          {
            'position': 1,
            'team': {'id': 57, 'name': 'Arsenal FC', 'shortName': 'Arsenal', 'tla': 'ARS'},
            'playedGames': 14,
            'won': 10,
            'draw': 3,
            'lost': 1,
            'points': 33,
            'goalsFor': 29,
            'goalsAgainst': 10,
            'goalDifference': 19,
          },
        ],
      });

      expect(table.table.length, equals(1));
      expect(table.table.first.points, equals(33));
      expect(table.table.first.team.badgeCode, equals('ARS'));
    });
  });
}
