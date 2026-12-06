import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/models.dart';
import 'live_data_store.dart';

/// Cloud Firestore implementation of [LiveDataStore] streaming directly from
/// the `competitions`, `matches`, and `standings` collections.
class FirestoreLiveDataStore implements LiveDataStore {
  final FirebaseFirestore _firestore;

  FirestoreLiveDataStore({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Computes the UTC half-open interval `[startUtc, endUtc)` covering the
  /// user's local calendar day for [date].
  static ({DateTime startUtc, DateTime endUtc}) localDayUtcRange(
    DateTime date,
  ) {
    final startLocal = DateTime(date.year, date.month, date.day);
    final endLocal = DateTime(date.year, date.month, date.day + 1);
    return (startUtc: startLocal.toUtc(), endUtc: endLocal.toUtc());
  }

  @override
  Stream<List<CompetitionBrief>> watchCompetitions() {
    return _firestore
        .collection('competitions')
        .orderBy('sortOrder')
        .snapshots()
        .map(_mapCompetitionsSnapshot);
  }

  @override
  Future<List<CompetitionBrief>> getCompetitions() async {
    final snapshot = await _firestore
        .collection('competitions')
        .orderBy('sortOrder')
        .get();
    return _mapCompetitionsSnapshot(snapshot);
  }

  @override
  Stream<List<MatchModel>> watchMatchesByDate(DateTime date) {
    return _matchesByDateQuery(date).snapshots().map(_mapMatchesSnapshot);
  }

  @override
  Future<List<MatchModel>> getMatchesByDate(DateTime date) async {
    final snapshot = await _matchesByDateQuery(date).get();
    return _mapMatchesSnapshot(snapshot);
  }

  @override
  Stream<List<MatchModel>> watchCompetitionMatches(String code) {
    return _competitionMatchesQuery(code).snapshots().map(_mapMatchesSnapshot);
  }

  @override
  Future<List<MatchModel>> getCompetitionMatches(String code) async {
    final snapshot = await _competitionMatchesQuery(code).get();
    return _mapMatchesSnapshot(snapshot);
  }

  @override
  Stream<MatchModel?> watchMatchDetail(int matchId) {
    return _firestore
        .collection('matches')
        .doc('$matchId')
        .snapshots()
        .map(_mapMatchSnapshot);
  }

  @override
  Future<MatchModel?> getMatchDetail(int matchId) async {
    final snapshot = await _firestore.collection('matches').doc('$matchId').get();
    return _mapMatchSnapshot(snapshot);
  }

  @override
  Stream<List<StandingTable>> watchStandings(String code) {
    return _firestore
        .collection('standings')
        .doc(code.toUpperCase())
        .snapshots()
        .map(_mapStandingsSnapshot);
  }

  @override
  Future<List<StandingTable>> getStandings(String code) async {
    final snapshot = await _firestore
        .collection('standings')
        .doc(code.toUpperCase())
        .get();
    return _mapStandingsSnapshot(snapshot);
  }

  Query<Map<String, dynamic>> _matchesByDateQuery(DateTime date) {
    final range = localDayUtcRange(date);
    return _firestore
        .collection('matches')
        .where(
          'utcDate',
          isGreaterThanOrEqualTo: Timestamp.fromDate(range.startUtc),
        )
        .where('utcDate', isLessThan: Timestamp.fromDate(range.endUtc))
        .orderBy('utcDate');
  }

  Query<Map<String, dynamic>> _competitionMatchesQuery(String code) {
    return _firestore
        .collection('matches')
        .where('competition.code', isEqualTo: code.toUpperCase())
        .orderBy('utcDate');
  }

  List<CompetitionBrief> _mapCompetitionsSnapshot(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) {
    return snapshot.docs
        .map((doc) => CompetitionBrief.fromJson(doc.data()))
        .toList();
  }

  List<MatchModel> _mapMatchesSnapshot(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) {
    return snapshot.docs
        .map((doc) => MatchModel.fromFirestore(doc.data()))
        .toList();
  }

  MatchModel? _mapMatchSnapshot(DocumentSnapshot<Map<String, dynamic>> doc) {
    if (!doc.exists) return null;
    final data = doc.data();
    if (data == null) return null;
    return MatchModel.fromFirestore(data);
  }

  List<StandingTable> _mapStandingsSnapshot(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    if (!doc.exists) return const [];
    return StandingTable.listFromFirestore(doc.data());
  }

  @override
  void dispose() {}
}
