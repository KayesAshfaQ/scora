import '../../../core/models/models.dart';

import '../../../core/data/mock_live_data_store.dart';

class MatchDetailRepository {
  final MockLiveDataStore store;

  MatchDetailRepository({required this.store});

  Stream<MatchModel?> watchMatchDetail(int matchId) {
    return store.watchMatchDetail(matchId);
  }

  Future<MatchModel?> getMatchDetail(int matchId) {
    return store.getMatchDetail(matchId);
  }
}
