import '../../../core/data/live_data_store.dart';
import '../../../core/models/models.dart';

class StandingsRepository {
  final LiveDataStore store;

  StandingsRepository({required this.store});

  Stream<List<StandingTable>> watchStandings(String competitionCode) {
    return store.watchStandings(competitionCode);
  }

  Future<List<StandingTable>> getStandings(String competitionCode) {
    return store.getStandings(competitionCode);
  }
}
