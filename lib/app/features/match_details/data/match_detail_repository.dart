import '../../../core/data/live_data_store.dart';
import '../../../core/models/models.dart';

class MatchDetailRepository {
  final LiveDataStore store;

  MatchDetailRepository({required this.store});

  Stream<MatchModel?> watchMatchDetail(int matchId) {
    return store.watchMatchDetail(matchId);
  }

  Future<MatchModel?> getMatchDetail(int matchId) {
    return store.getMatchDetail(matchId);
  }
}
