import '../models/models.dart';

/// Reactive contract for reading live football competitions, matches, and standings.
abstract class LiveDataStore {
  Stream<List<CompetitionBrief>> watchCompetitions();
  Future<List<CompetitionBrief>> getCompetitions();

  Stream<List<MatchModel>> watchMatchesByDate(DateTime date);
  Future<List<MatchModel>> getMatchesByDate(DateTime date);

  Stream<List<MatchModel>> watchCompetitionMatches(String code);
  Future<List<MatchModel>> getCompetitionMatches(String code);

  Stream<MatchModel?> watchMatchDetail(int matchId);
  Future<MatchModel?> getMatchDetail(int matchId);

  Stream<List<StandingTable>> watchStandings(String code);
  Future<List<StandingTable>> getStandings(String code);

  void dispose();
}
