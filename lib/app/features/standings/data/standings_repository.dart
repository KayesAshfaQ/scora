import '../../../core/models/models.dart';

import '../../../core/data/mock_live_data_store.dart';

class StandingsRepository {
  final MockLiveDataStore store;

  StandingsRepository({required this.store});

  Stream<List<StandingTable>> watchStandings(String competitionCode) {
    return store.watchStandings(competitionCode);
  }

  Future<List<StandingTable>> getStandings(String competitionCode) {
    return store.getStandings(competitionCode);
  }
}
