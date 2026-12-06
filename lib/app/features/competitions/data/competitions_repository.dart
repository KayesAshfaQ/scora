import '../../../core/data/live_data_store.dart';
import '../../../core/models/models.dart';

class CompetitionsRepository {
  final LiveDataStore store;

  CompetitionsRepository({required this.store});

  Stream<List<CompetitionBrief>> watchCompetitions() {
    return store.watchCompetitions();
  }

  Future<List<CompetitionBrief>> getCompetitions() {
    return store.getCompetitions();
  }

  Stream<List<MatchModel>> watchCompetitionMatches(String code) {
    return store.watchCompetitionMatches(code);
  }

  Future<List<MatchModel>> getCompetitionMatches(String code) {
    return store.getCompetitionMatches(code);
  }
}
