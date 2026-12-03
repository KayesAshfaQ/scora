import '../../../core/models/models.dart';

import '../../../core/data/mock_live_data_store.dart';

class FixturesRepository {
  final MockLiveDataStore store;

  FixturesRepository({required this.store});

  Stream<List<MatchModel>> watchMatchesByDate(DateTime date) {
    return store.watchMatchesByDate(date);
  }

  Future<List<MatchModel>> getMatchesByDate(DateTime date) {
    return store.getMatchesByDate(date);
  }
}
