import '../../../core/models/models.dart';

import '../../../core/data/mock_live_data_store.dart';

class CompetitionsRepository {
  final MockLiveDataStore store;

  CompetitionsRepository({required this.store});

  Stream<List<MatchModel>> watchCompetitionMatches(String code) {
    return store.watchCompetitionMatches(code);
  }

  Future<List<MatchModel>> getCompetitionMatches(String code) {
    return store.getCompetitionMatches(code);
  }
}
