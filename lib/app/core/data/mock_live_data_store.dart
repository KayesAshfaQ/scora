import 'dart:async';
import 'dart:math';

import '../constants/competition_constants.dart';
import '../models/models.dart';
import 'live_data_store.dart';

/// In-memory reactive store that serves dummy fixtures and standings
/// and simulates live match progression (minutes, half-time, goals, full-time).
class MockLiveDataStore implements LiveDataStore {
  final bool enableLiveSimulation;
  final Duration simulatedLatency;

  final List<MatchModel> _matches = [];
  final Map<String, List<StandingTable>> _standings = {};
  final StreamController<List<MatchModel>> _matchesController =
      StreamController<List<MatchModel>>.broadcast();
  final StreamController<Map<String, List<StandingTable>>>
      _standingsController =
      StreamController<Map<String, List<StandingTable>>>.broadcast();

  Timer? _simulationTimer;
  int _tickCount = 0;
  final Random _random = Random(42);

  MockLiveDataStore({
    this.enableLiveSimulation = true,
    this.simulatedLatency = const Duration(milliseconds: 250),
  }) {
    _seedData();
    if (enableLiveSimulation) {
      _simulationTimer = Timer.periodic(
        const Duration(seconds: 4),
        (_) => tickOnce(),
      );
    }
  }

  /// Streams ordered competition metadata for filter chips and headers.
  @override
  Stream<List<CompetitionBrief>> watchCompetitions() async* {
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    yield _buildCompetitions();
  }

  /// One-time fetch of competition metadata.
  @override
  Future<List<CompetitionBrief>> getCompetitions() async {
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    return _buildCompetitions();
  }

  List<CompetitionBrief> _buildCompetitions() {
    var order = 0;
    return CompetitionConstants.freeCompetitions.entries.map((entry) {
      final info = entry.value;
      return CompetitionBrief(
        id: 2000 + order,
        name: info['name'] ?? entry.key,
        code: entry.key,
        country: info['country'],
        flag: info['flag'],
        sortOrder: order++,
      );
    }).toList();
  }

  /// Streams matches for a specific local calendar date.
  @override
  Stream<List<MatchModel>> watchMatchesByDate(DateTime date) async* {
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    yield _filterMatchesByDate(date);
    yield* _matchesController.stream.map((_) => _filterMatchesByDate(date));
  }

  /// One-time fetch of matches for a specific local calendar date.
  @override
  Future<List<MatchModel>> getMatchesByDate(DateTime date) async {
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    return _filterMatchesByDate(date);
  }

  /// Streams all matches for a competition code.
  @override
  Stream<List<MatchModel>> watchCompetitionMatches(String code) async* {
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    yield _filterMatchesByCompetition(code);
    yield* _matchesController.stream
        .map((_) => _filterMatchesByCompetition(code));
  }

  /// One-time fetch of competition matches.
  @override
  Future<List<MatchModel>> getCompetitionMatches(String code) async {
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    return _filterMatchesByCompetition(code);
  }

  /// Streams a single match by ID.
  @override
  Stream<MatchModel?> watchMatchDetail(int matchId) async* {
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    yield _findMatchById(matchId);
    yield* _matchesController.stream.map((_) => _findMatchById(matchId));
  }

  /// One-time fetch of a single match.
  @override
  Future<MatchModel?> getMatchDetail(int matchId) async {
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    return _findMatchById(matchId);
  }

  /// Streams standings for a competition code.
  @override
  Stream<List<StandingTable>> watchStandings(String code) async* {
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    yield _getStandingsForCode(code);
    yield* _standingsController.stream.map((_) => _getStandingsForCode(code));
  }

  /// One-time fetch of standings.
  @override
  Future<List<StandingTable>> getStandings(String code) async {
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    return _getStandingsForCode(code);
  }

  /// Advances live matches by one simulation step and broadcasts changes.
  void tickOnce() {
    _tickCount++;
    bool changed = false;

    for (var i = 0; i < _matches.length; i++) {
      final match = _matches[i];
      if (!match.status.isLive) continue;

      changed = true;
      final currentMinute = match.minute ?? 1;

      // Half-time pause handling
      if (match.status == MatchStatus.paused) {
        if (_tickCount % 2 == 0) {
          _matches[i] = match.copyWith(
            status: MatchStatus.inPlay,
            minute: 46,
          );
        }
        continue;
      }

      final nextMinute = currentMinute + 1;

      if (nextMinute == 45) {
        _matches[i] = match.copyWith(
          status: MatchStatus.paused,
          minute: 45,
          score: match.score.copyWith(
            halfTime: ScoreTime(
              home: match.score.fullTime.home ?? 0,
              away: match.score.fullTime.away ?? 0,
            ),
          ),
        );
        continue;
      }

      if (nextMinute >= 90) {
        final home = match.score.fullTime.home ?? 0;
        final away = match.score.fullTime.away ?? 0;
        final winner = home > away
            ? 'HOME_TEAM'
            : (away > home ? 'AWAY_TEAM' : 'DRAW');
        _matches[i] = match.copyWith(
          status: MatchStatus.finished,
          minute: 90,
          score: match.score.copyWith(winner: winner),
        );
        continue;
      }

      // Periodically simulate a goal on one of the live matches
      var updatedScore = match.score;
      final shouldScore =
          (_tickCount + match.id) % 4 == 0 && _random.nextInt(10) < 4;
      if (shouldScore) {
        final homeScores = _random.nextBool();
        final currentHome = match.score.fullTime.home ?? 0;
        final currentAway = match.score.fullTime.away ?? 0;
        updatedScore = match.score.copyWith(
          fullTime: ScoreTime(
            home: homeScores ? currentHome + 1 : currentHome,
            away: homeScores ? currentAway : currentAway + 1,
          ),
        );
      }

      _matches[i] = match.copyWith(
        minute: nextMinute,
        score: updatedScore,
      );
    }

    if (changed && !_matchesController.isClosed) {
      _matchesController.add(List.unmodifiable(_matches));
    }
  }

  List<MatchModel> _filterMatchesByDate(DateTime date) {
    final filtered = _matches.where((m) {
      final local = m.utcDate.toLocal();
      return local.year == date.year &&
          local.month == date.month &&
          local.day == date.day;
    }).toList();
    filtered.sort((a, b) => a.utcDate.compareTo(b.utcDate));
    return filtered;
  }

  List<MatchModel> _filterMatchesByCompetition(String code) {
    final upper = code.toUpperCase();
    final filtered = _matches
        .where((m) => m.competition.code.toUpperCase() == upper)
        .toList();
    filtered.sort((a, b) => a.utcDate.compareTo(b.utcDate));
    return filtered;
  }

  MatchModel? _findMatchById(int id) {
    for (final match in _matches) {
      if (match.id == id) return match;
    }
    return null;
  }

  List<StandingTable> _getStandingsForCode(String code) {
    final upper = code.toUpperCase();
    return _standings[upper] ?? _buildFallbackStanding(upper);
  }

  List<StandingTable> _buildFallbackStanding(String code) {
    final info = CompetitionConstants.freeCompetitions[code];
    final compName = info?['name'] ?? code;
    final entries = List.generate(6, (index) {
      final pos = index + 1;
      final won = 10 - index;
      final draw = 2 + (index % 2);
      final lost = index + 1;
      final played = won + draw + lost;
      final gf = 26 - index * 3;
      final ga = 10 + index * 2;
      return StandingEntry(
        position: pos,
        team: TeamBrief(
          id: 9000 + index,
          name: '$compName Club $pos',
          shortName: '$code FC $pos',
          tla: '$code$pos'.substring(0, 3),
        ),
        playedGames: played,
        won: won,
        draw: draw,
        lost: lost,
        points: won * 3 + draw,
        goalsFor: gf,
        goalsAgainst: ga,
        goalDifference: gf - ga,
      );
    });

    return [
      StandingTable(
        stage: 'REGULAR_SEASON',
        type: 'TOTAL',
        table: entries,
      ),
    ];
  }

  void _seedData() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    DateTime atLocal(int dayOffset, int hour, int minute) {
      return today
          .add(Duration(days: dayOffset))
          .add(Duration(hours: hour, minutes: minute))
          .toUtc();
    }

    const pl = CompetitionBrief(
      id: 2021,
      name: 'Premier League',
      code: 'PL',
      type: 'LEAGUE',
    );
    const pd = CompetitionBrief(
      id: 2014,
      name: 'La Liga',
      code: 'PD',
      type: 'LEAGUE',
    );
    const bl1 = CompetitionBrief(
      id: 2002,
      name: 'Bundesliga',
      code: 'BL1',
      type: 'LEAGUE',
    );
    const sa = CompetitionBrief(
      id: 2019,
      name: 'Serie A',
      code: 'SA',
      type: 'LEAGUE',
    );
    const fl1 = CompetitionBrief(
      id: 2015,
      name: 'Ligue 1',
      code: 'FL1',
      type: 'LEAGUE',
    );
    const cl = CompetitionBrief(
      id: 2001,
      name: 'Champions League',
      code: 'CL',
      type: 'CUP',
    );
    const elc = CompetitionBrief(
      id: 2016,
      name: 'Championship',
      code: 'ELC',
      type: 'LEAGUE',
    );
    const ded = CompetitionBrief(
      id: 2003,
      name: 'Eredivisie',
      code: 'DED',
      type: 'LEAGUE',
    );
    const ppl = CompetitionBrief(
      id: 2017,
      name: 'Primeira Liga',
      code: 'PPL',
      type: 'LEAGUE',
    );

    const arsenal = TeamBrief(id: 57, name: 'Arsenal FC', shortName: 'Arsenal', tla: 'ARS');
    const chelsea = TeamBrief(id: 61, name: 'Chelsea FC', shortName: 'Chelsea', tla: 'CHE');
    const manCity = TeamBrief(id: 65, name: 'Manchester City FC', shortName: 'Man City', tla: 'MCI');
    const liverpool = TeamBrief(id: 64, name: 'Liverpool FC', shortName: 'Liverpool', tla: 'LIV');
    const manUtd = TeamBrief(id: 66, name: 'Manchester United FC', shortName: 'Man United', tla: 'MUN');
    const spurs = TeamBrief(id: 73, name: 'Tottenham Hotspur FC', shortName: 'Tottenham', tla: 'TOT');
    const newcastle = TeamBrief(id: 67, name: 'Newcastle United FC', shortName: 'Newcastle', tla: 'NEW');
    const villa = TeamBrief(id: 58, name: 'Aston Villa FC', shortName: 'Aston Villa', tla: 'AVL');

    const realMadrid = TeamBrief(id: 86, name: 'Real Madrid CF', shortName: 'Real Madrid', tla: 'RMA');
    const barcelona = TeamBrief(id: 81, name: 'FC Barcelona', shortName: 'Barcelona', tla: 'BAR');
    const atletico = TeamBrief(id: 78, name: 'Club Atlético de Madrid', shortName: 'Atlético', tla: 'ATM');
    const sevilla = TeamBrief(id: 559, name: 'Sevilla FC', shortName: 'Sevilla', tla: 'SEV');
    const sociedad = TeamBrief(id: 92, name: 'Real Sociedad', shortName: 'Sociedad', tla: 'RSO');
    const villarreal = TeamBrief(id: 94, name: 'Villarreal CF', shortName: 'Villarreal', tla: 'VIL');

    const bayern = TeamBrief(id: 5, name: 'FC Bayern München', shortName: 'Bayern', tla: 'BAY');
    const dortmund = TeamBrief(id: 4, name: 'Borussia Dortmund', shortName: 'Dortmund', tla: 'BVB');
    const leverkusen = TeamBrief(id: 3, name: 'Bayer 04 Leverkusen', shortName: 'Leverkusen', tla: 'LEV');
    const leipzig = TeamBrief(id: 721, name: 'RB Leipzig', shortName: 'RB Leipzig', tla: 'RBL');

    const inter = TeamBrief(id: 108, name: 'FC Internazionale Milano', shortName: 'Inter', tla: 'INT');
    const milan = TeamBrief(id: 98, name: 'AC Milan', shortName: 'AC Milan', tla: 'ACM');
    const juve = TeamBrief(id: 109, name: 'Juventus FC', shortName: 'Juventus', tla: 'JUV');
    const napoli = TeamBrief(id: 113, name: 'SSC Napoli', shortName: 'Napoli', tla: 'NAP');
    const roma = TeamBrief(id: 100, name: 'AS Roma', shortName: 'Roma', tla: 'ROM');

    const psg = TeamBrief(id: 524, name: 'Paris Saint-Germain FC', shortName: 'PSG', tla: 'PSG');
    const marseille = TeamBrief(id: 516, name: 'Olympique de Marseille', shortName: 'Marseille', tla: 'OM');
    const lyon = TeamBrief(id: 523, name: 'Olympique Lyonnais', shortName: 'Lyon', tla: 'LYO');
    const monaco = TeamBrief(id: 548, name: 'AS Monaco FC', shortName: 'Monaco', tla: 'ASM');

    const ajax = TeamBrief(id: 678, name: 'AFC Ajax', shortName: 'Ajax', tla: 'AJA');
    const psv = TeamBrief(id: 674, name: 'PSV Eindhoven', shortName: 'PSV', tla: 'PSV');
    const benfica = TeamBrief(id: 1903, name: 'SL Benfica', shortName: 'Benfica', tla: 'BEN');
    const porto = TeamBrief(id: 503, name: 'FC Porto', shortName: 'Porto', tla: 'POR');
    const leeds = TeamBrief(id: 341, name: 'Leeds United FC', shortName: 'Leeds', tla: 'LEE');
    const burnley = TeamBrief(id: 328, name: 'Burnley FC', shortName: 'Burnley', tla: 'BUR');

    _matches.addAll([
      // TODAY — Finished, Live (IN_PLAY / PAUSED), Timed, Postponed
      MatchModel(
        id: 1001,
        competition: pl,
        utcDate: atLocal(0, 12, 30),
        status: MatchStatus.finished,
        minute: 90,
        matchday: 15,
        stage: 'REGULAR_SEASON',
        venue: 'Anfield',
        homeTeam: liverpool,
        awayTeam: newcastle,
        score: const ScoreModel(
          winner: 'HOME_TEAM',
          duration: 'REGULAR',
          fullTime: ScoreTime(home: 3, away: 1),
          halfTime: ScoreTime(home: 1, away: 1),
        ),
      ),
      MatchModel(
        id: 1002,
        competition: pl,
        utcDate: atLocal(0, 15, 0),
        status: MatchStatus.inPlay,
        minute: 67,
        matchday: 15,
        stage: 'REGULAR_SEASON',
        venue: 'Emirates Stadium',
        homeTeam: arsenal,
        awayTeam: chelsea,
        score: const ScoreModel(
          duration: 'REGULAR',
          fullTime: ScoreTime(home: 2, away: 1),
          halfTime: ScoreTime(home: 1, away: 0),
        ),
      ),
      MatchModel(
        id: 1003,
        competition: pl,
        utcDate: atLocal(0, 15, 30),
        status: MatchStatus.paused,
        minute: 45,
        matchday: 15,
        stage: 'REGULAR_SEASON',
        venue: 'Etihad Stadium',
        homeTeam: manCity,
        awayTeam: spurs,
        score: const ScoreModel(
          duration: 'REGULAR',
          fullTime: ScoreTime(home: 1, away: 1),
          halfTime: ScoreTime(home: 1, away: 1),
        ),
      ),
      MatchModel(
        id: 1004,
        competition: pl,
        utcDate: atLocal(0, 20, 0),
        status: MatchStatus.timed,
        matchday: 15,
        stage: 'REGULAR_SEASON',
        venue: 'Old Trafford',
        homeTeam: manUtd,
        awayTeam: villa,
        score: const ScoreModel(
          fullTime: ScoreTime(),
          halfTime: ScoreTime(),
        ),
      ),
      MatchModel(
        id: 1005,
        competition: pd,
        utcDate: atLocal(0, 16, 15),
        status: MatchStatus.inPlay,
        minute: 41,
        matchday: 16,
        stage: 'REGULAR_SEASON',
        venue: 'Santiago Bernabéu',
        homeTeam: realMadrid,
        awayTeam: atletico,
        score: const ScoreModel(
          duration: 'REGULAR',
          fullTime: ScoreTime(home: 1, away: 0),
          halfTime: ScoreTime(),
        ),
      ),
      MatchModel(
        id: 1006,
        competition: pd,
        utcDate: atLocal(0, 21, 0),
        status: MatchStatus.timed,
        matchday: 16,
        stage: 'REGULAR_SEASON',
        venue: 'Estadi Olímpic',
        homeTeam: barcelona,
        awayTeam: sevilla,
        score: const ScoreModel(
          fullTime: ScoreTime(),
          halfTime: ScoreTime(),
        ),
      ),
      MatchModel(
        id: 1007,
        competition: bl1,
        utcDate: atLocal(0, 14, 30),
        status: MatchStatus.inPlay,
        minute: 78,
        matchday: 13,
        stage: 'REGULAR_SEASON',
        venue: 'Allianz Arena',
        homeTeam: bayern,
        awayTeam: dortmund,
        score: const ScoreModel(
          duration: 'REGULAR',
          fullTime: ScoreTime(home: 3, away: 2),
          halfTime: ScoreTime(home: 2, away: 1),
        ),
      ),
      MatchModel(
        id: 1008,
        competition: bl1,
        utcDate: atLocal(0, 17, 30),
        status: MatchStatus.postponed,
        matchday: 13,
        stage: 'REGULAR_SEASON',
        venue: 'BayArena',
        homeTeam: leverkusen,
        awayTeam: leipzig,
        score: const ScoreModel(
          fullTime: ScoreTime(),
          halfTime: ScoreTime(),
        ),
      ),
      MatchModel(
        id: 1009,
        competition: sa,
        utcDate: atLocal(0, 14, 0),
        status: MatchStatus.finished,
        minute: 90,
        matchday: 14,
        stage: 'REGULAR_SEASON',
        venue: 'Stadio Diego Armando Maradona',
        homeTeam: napoli,
        awayTeam: roma,
        score: const ScoreModel(
          winner: 'HOME_TEAM',
          duration: 'REGULAR',
          fullTime: ScoreTime(home: 2, away: 0),
          halfTime: ScoreTime(home: 1, away: 0),
        ),
      ),
      MatchModel(
        id: 1010,
        competition: sa,
        utcDate: atLocal(0, 16, 45),
        status: MatchStatus.inPlay,
        minute: 23,
        matchday: 14,
        stage: 'REGULAR_SEASON',
        venue: 'San Siro',
        homeTeam: inter,
        awayTeam: juve,
        score: const ScoreModel(
          duration: 'REGULAR',
          fullTime: ScoreTime(home: 0, away: 1),
          halfTime: ScoreTime(),
        ),
      ),
      MatchModel(
        id: 1011,
        competition: fl1,
        utcDate: atLocal(0, 20, 45),
        status: MatchStatus.timed,
        matchday: 14,
        stage: 'REGULAR_SEASON',
        venue: 'Parc des Princes',
        homeTeam: psg,
        awayTeam: marseille,
        score: const ScoreModel(
          fullTime: ScoreTime(),
          halfTime: ScoreTime(),
        ),
      ),
      MatchModel(
        id: 1012,
        competition: cl,
        utcDate: atLocal(0, 13, 0),
        status: MatchStatus.finished,
        minute: 90,
        matchday: 6,
        stage: 'LEAGUE_STAGE',
        group: 'LEAGUE_PHASE',
        venue: 'San Siro',
        homeTeam: milan,
        awayTeam: monaco,
        score: const ScoreModel(
          winner: 'DRAW',
          duration: 'REGULAR',
          fullTime: ScoreTime(home: 2, away: 2),
          halfTime: ScoreTime(home: 0, away: 1),
        ),
      ),

      // YESTERDAY (-1)
      MatchModel(
        id: 2001,
        competition: cl,
        utcDate: atLocal(-1, 20, 0),
        status: MatchStatus.finished,
        minute: 90,
        matchday: 6,
        stage: 'LEAGUE_STAGE',
        group: 'LEAGUE_PHASE',
        venue: 'Santiago Bernabéu',
        homeTeam: realMadrid,
        awayTeam: manCity,
        score: const ScoreModel(
          winner: 'HOME_TEAM',
          duration: 'REGULAR',
          fullTime: ScoreTime(home: 3, away: 2),
          halfTime: ScoreTime(home: 1, away: 1),
        ),
      ),
      MatchModel(
        id: 2002,
        competition: cl,
        utcDate: atLocal(-1, 20, 0),
        status: MatchStatus.finished,
        minute: 90,
        matchday: 6,
        stage: 'LEAGUE_STAGE',
        group: 'LEAGUE_PHASE',
        venue: 'Estadi Olímpic',
        homeTeam: barcelona,
        awayTeam: bayern,
        score: const ScoreModel(
          winner: 'HOME_TEAM',
          duration: 'REGULAR',
          fullTime: ScoreTime(home: 4, away: 1),
          halfTime: ScoreTime(home: 2, away: 1),
        ),
      ),
      MatchModel(
        id: 2003,
        competition: elc,
        utcDate: atLocal(-1, 19, 45),
        status: MatchStatus.finished,
        minute: 90,
        matchday: 19,
        stage: 'REGULAR_SEASON',
        venue: 'Elland Road',
        homeTeam: leeds,
        awayTeam: burnley,
        score: const ScoreModel(
          winner: 'DRAW',
          duration: 'REGULAR',
          fullTime: ScoreTime(home: 1, away: 1),
          halfTime: ScoreTime(home: 0, away: 0),
        ),
      ),

      // -2 DAYS
      MatchModel(
        id: 2004,
        competition: ded,
        utcDate: atLocal(-2, 19, 0),
        status: MatchStatus.finished,
        minute: 90,
        matchday: 14,
        stage: 'REGULAR_SEASON',
        venue: 'Johan Cruijff Arena',
        homeTeam: ajax,
        awayTeam: psv,
        score: const ScoreModel(
          winner: 'AWAY_TEAM',
          duration: 'REGULAR',
          fullTime: ScoreTime(home: 1, away: 2),
          halfTime: ScoreTime(home: 1, away: 0),
        ),
      ),
      MatchModel(
        id: 2005,
        competition: ppl,
        utcDate: atLocal(-2, 20, 30),
        status: MatchStatus.finished,
        minute: 90,
        matchday: 12,
        stage: 'REGULAR_SEASON',
        venue: 'Estádio da Luz',
        homeTeam: benfica,
        awayTeam: porto,
        score: const ScoreModel(
          winner: 'HOME_TEAM',
          duration: 'REGULAR',
          fullTime: ScoreTime(home: 2, away: 0),
          halfTime: ScoreTime(home: 1, away: 0),
        ),
      ),

      // -3 DAYS
      MatchModel(
        id: 2006,
        competition: pd,
        utcDate: atLocal(-3, 20, 0),
        status: MatchStatus.finished,
        minute: 90,
        matchday: 15,
        stage: 'REGULAR_SEASON',
        venue: 'Reale Arena',
        homeTeam: sociedad,
        awayTeam: villarreal,
        score: const ScoreModel(
          winner: 'HOME_TEAM',
          duration: 'REGULAR',
          fullTime: ScoreTime(home: 1, away: 0),
          halfTime: ScoreTime(home: 0, away: 0),
        ),
      ),

      // TOMORROW (+1)
      MatchModel(
        id: 3001,
        competition: pl,
        utcDate: atLocal(1, 16, 30),
        status: MatchStatus.timed,
        matchday: 15,
        stage: 'REGULAR_SEASON',
        venue: 'Villa Park',
        homeTeam: villa,
        awayTeam: arsenal,
        score: const ScoreModel(
          fullTime: ScoreTime(),
          halfTime: ScoreTime(),
        ),
      ),
      MatchModel(
        id: 3002,
        competition: sa,
        utcDate: atLocal(1, 19, 45),
        status: MatchStatus.timed,
        matchday: 14,
        stage: 'REGULAR_SEASON',
        venue: 'San Siro',
        homeTeam: milan,
        awayTeam: napoli,
        score: const ScoreModel(
          fullTime: ScoreTime(),
          halfTime: ScoreTime(),
        ),
      ),
      MatchModel(
        id: 3003,
        competition: fl1,
        utcDate: atLocal(1, 20, 0),
        status: MatchStatus.timed,
        matchday: 14,
        stage: 'REGULAR_SEASON',
        venue: 'Groupama Stadium',
        homeTeam: lyon,
        awayTeam: monaco,
        score: const ScoreModel(
          fullTime: ScoreTime(),
          halfTime: ScoreTime(),
        ),
      ),

      // +2 DAYS
      MatchModel(
        id: 3004,
        competition: cl,
        utcDate: atLocal(2, 20, 0),
        status: MatchStatus.timed,
        matchday: 6,
        stage: 'LEAGUE_STAGE',
        group: 'LEAGUE_PHASE',
        venue: 'Anfield',
        homeTeam: liverpool,
        awayTeam: psg,
        score: const ScoreModel(
          fullTime: ScoreTime(),
          halfTime: ScoreTime(),
        ),
      ),
      MatchModel(
        id: 3005,
        competition: bl1,
        utcDate: atLocal(2, 19, 30),
        status: MatchStatus.timed,
        matchday: 14,
        stage: 'REGULAR_SEASON',
        venue: 'Signal Iduna Park',
        homeTeam: dortmund,
        awayTeam: leverkusen,
        score: const ScoreModel(
          fullTime: ScoreTime(),
          halfTime: ScoreTime(),
        ),
      ),

      // +3 DAYS
      MatchModel(
        id: 3006,
        competition: pd,
        utcDate: atLocal(3, 20, 0),
        status: MatchStatus.scheduled,
        matchday: 17,
        stage: 'REGULAR_SEASON',
        venue: 'Metropolitano',
        homeTeam: atletico,
        awayTeam: barcelona,
        score: const ScoreModel(
          fullTime: ScoreTime(),
          halfTime: ScoreTime(),
        ),
      ),
    ]);

    _standings['PL'] = [
      StandingTable(
        stage: 'REGULAR_SEASON',
        type: 'TOTAL',
        table: [
          _standing(1, liverpool, 14, 11, 2, 1, 29, 11),
          _standing(2, arsenal, 14, 9, 4, 1, 28, 13),
          _standing(3, chelsea, 14, 8, 4, 2, 31, 15),
          _standing(4, manCity, 14, 8, 3, 3, 27, 18),
          _standing(5, villa, 14, 7, 3, 4, 22, 19),
          _standing(6, spurs, 14, 6, 3, 5, 28, 17),
          _standing(7, newcastle, 14, 5, 5, 4, 19, 17),
          _standing(8, manUtd, 14, 5, 4, 5, 17, 16),
        ],
      ),
    ];

    _standings['PD'] = [
      StandingTable(
        stage: 'REGULAR_SEASON',
        type: 'TOTAL',
        table: [
          _standing(1, barcelona, 15, 12, 1, 2, 43, 16),
          _standing(2, realMadrid, 15, 11, 3, 1, 34, 13),
          _standing(3, atletico, 15, 10, 4, 1, 28, 9),
          _standing(4, villarreal, 15, 8, 4, 3, 27, 21),
          _standing(5, sociedad, 15, 7, 3, 5, 18, 14),
          _standing(6, sevilla, 15, 5, 4, 6, 17, 21),
        ],
      ),
    ];

    _standings['BL1'] = [
      StandingTable(
        stage: 'REGULAR_SEASON',
        type: 'TOTAL',
        table: [
          _standing(1, bayern, 12, 9, 3, 0, 37, 8),
          _standing(2, leverkusen, 12, 7, 4, 1, 28, 18),
          _standing(3, leipzig, 12, 7, 2, 3, 21, 14),
          _standing(4, dortmund, 12, 6, 3, 3, 23, 19),
        ],
      ),
    ];

    _standings['SA'] = [
      StandingTable(
        stage: 'REGULAR_SEASON',
        type: 'TOTAL',
        table: [
          _standing(1, napoli, 14, 10, 2, 2, 23, 9),
          _standing(2, inter, 13, 9, 3, 1, 31, 14),
          _standing(3, juve, 13, 6, 7, 0, 21, 8),
          _standing(4, milan, 13, 6, 4, 3, 23, 14),
          _standing(5, roma, 14, 4, 4, 6, 14, 19),
        ],
      ),
    ];

    _standings['FL1'] = [
      StandingTable(
        stage: 'REGULAR_SEASON',
        type: 'TOTAL',
        table: [
          _standing(1, psg, 13, 10, 3, 0, 37, 11),
          _standing(2, marseille, 13, 8, 2, 3, 29, 17),
          _standing(3, monaco, 13, 8, 2, 3, 22, 12),
          _standing(4, lyon, 13, 6, 4, 3, 23, 17),
        ],
      ),
    ];

    _standings['CL'] = [
      StandingTable(
        stage: 'LEAGUE_STAGE',
        type: 'TOTAL',
        group: 'LEAGUE_PHASE',
        table: [
          _standing(1, liverpool, 5, 5, 0, 0, 12, 1),
          _standing(2, inter, 5, 4, 1, 0, 7, 0),
          _standing(3, barcelona, 5, 4, 0, 1, 18, 5),
          _standing(4, arsenal, 5, 3, 1, 1, 8, 2),
          _standing(5, bayern, 5, 3, 0, 2, 12, 7),
          _standing(6, realMadrid, 5, 2, 0, 3, 9, 9),
          _standing(7, psg, 5, 1, 1, 3, 3, 6),
        ],
      ),
    ];
  }

  StandingEntry _standing(
    int pos,
    TeamBrief team,
    int played,
    int won,
    int draw,
    int lost,
    int gf,
    int ga,
  ) {
    return StandingEntry(
      position: pos,
      team: team,
      playedGames: played,
      won: won,
      draw: draw,
      lost: lost,
      points: won * 3 + draw,
      goalsFor: gf,
      goalsAgainst: ga,
      goalDifference: gf - ga,
    );
  }

  @override
  void dispose() {
    _simulationTimer?.cancel();
    _matchesController.close();
    _standingsController.close();
  }
}
