import '../../../core/data/live_data_store.dart';
import '../../../core/models/models.dart';

class FixturesRepository {
  final LiveDataStore store;

  FixturesRepository({required this.store});

  Stream<List<MatchModel>> watchMatchesByDate(DateTime date) {
    return store.watchMatchesByDate(date);
  }

  Future<List<MatchModel>> getMatchesByDate(DateTime date) {
    return store.getMatchesByDate(date);
  }
}
