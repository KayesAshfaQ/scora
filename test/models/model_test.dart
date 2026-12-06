import 'package:cloud_firestore/cloud_firestore.dart';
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

    test('MatchModel.fromFirestore parses nested Phase 1 Firestore document and Timestamp', () {
      final utcTime = DateTime.utc(2026, 12, 6, 9, 0);
      final match = MatchModel.fromFirestore({
        'id': 1002,
        'competition': {
          'id': 2021,
          'name': 'Premier League',
          'code': 'PL',
          'type': 'LEAGUE',
          'emblem': null,
        },
        'utcDate': Timestamp.fromDate(utcTime),
        'status': 'IN_PLAY',
        'minute': 67,
        'matchday': 15,
        'stage': 'REGULAR_SEASON',
        'group': null,
        'venue': 'Emirates Stadium',
        'homeTeam': {
          'id': 57,
          'name': 'Arsenal FC',
          'shortName': 'Arsenal',
          'tla': 'ARS',
          'crest': null,
        },
        'awayTeam': {
          'id': 61,
          'name': 'Chelsea FC',
          'shortName': 'Chelsea',
          'tla': 'CHE',
          'crest': null,
        },
        'score': {
          'winner': null,
          'duration': 'REGULAR',
          'fullTime': {'home': 2, 'away': 1},
          'halfTime': {'home': 1, 'away': 0},
        },
      });

      expect(match.id, equals(1002));
      expect(match.competition.code, equals('PL'));
      expect(match.competition.type, equals('LEAGUE'));
      expect(match.utcDate.toUtc(), equals(utcTime));
      expect(match.status, equals(MatchStatus.inPlay));
      expect(match.minute, equals(67));
      expect(match.homeTeam.tla, equals('ARS'));
      expect(match.awayTeam.tla, equals('CHE'));
      expect(match.score.fullTime.home, equals(2));
      expect(match.score.fullTime.away, equals(1));
      expect(match.score.halfTime.home, equals(1));
      expect(match.score.halfTime.away, equals(0));
      expect(match.toJson()['status'], equals('IN_PLAY'));
    });

    test('CompetitionBrief.fromJson parses Firestore metadata fields', () {
      final comp = CompetitionBrief.fromJson({
        'id': 2021,
        'code': 'PL',
        'name': 'Premier League',
        'type': 'LEAGUE',
        'country': 'England',
        'flag': '🏴󠁧󠁢󠁥󠁮󠁧󠁿',
        'emblem': null,
        'sortOrder': 0,
      });

      expect(comp.code, equals('PL'));
      expect(comp.country, equals('England'));
      expect(comp.flag, equals('🏴󠁧󠁢󠁥󠁮󠁧󠁿'));
      expect(comp.sortOrder, equals(0));
    });

    test('StandingTable.listFromFirestore parses standings/{code} tables array', () {
      final tables = StandingTable.listFromFirestore({
        'competitionCode': 'PL',
        'tables': [
          {
            'stage': 'REGULAR_SEASON',
            'type': 'TOTAL',
            'group': null,
            'table': [
              {
                'position': 1,
                'team': {
                  'id': 64,
                  'name': 'Liverpool FC',
                  'shortName': 'Liverpool',
                  'tla': 'LIV',
                },
                'playedGames': 14,
                'won': 11,
                'draw': 2,
                'lost': 1,
                'points': 35,
                'goalsFor': 29,
                'goalsAgainst': 11,
                'goalDifference': 18,
              },
            ],
          },
        ],
      });

      expect(tables, hasLength(1));
      expect(tables.first.table.first.team.tla, equals('LIV'));
      expect(tables.first.table.first.points, equals(35));
      expect(StandingTable.listFromFirestore(null), isEmpty);
    });
  });
}
