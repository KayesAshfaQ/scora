import 'dart:async';

import 'package:flutter/foundation.dart';
import '../../../core/models/models.dart';

import '../data/competitions_repository.dart';

class CompetitionsProvider extends ChangeNotifier {
  final CompetitionsRepository repository;

  bool _isLoading = false;
  String? _errorMessage;
  List<MatchModel> _matches = [];
  List<CompetitionBrief> _competitions = [];
  StreamSubscription<List<MatchModel>>? _matchesSubscription;
  StreamSubscription<List<CompetitionBrief>>? _competitionsSubscription;
  String? _currentCode;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<MatchModel> get matches => _matches;
  List<CompetitionBrief> get competitions => _competitions;

  CompetitionsProvider({required this.repository}) {
    subscribeToCompetitions();
  }

  void subscribeToCompetitions() {
    _competitionsSubscription?.cancel();
    _competitionsSubscription = repository.watchCompetitions().listen(
      (data) {
        _competitions = data;
        notifyListeners();
      },
      onError: (Object error) {
        debugPrint('Failed to watch competitions: $error');
      },
    );
  }

  void subscribeToCompetitionMatches(
    String code, {
    bool forceRefresh = false,
  }) {
    if (!forceRefresh && _currentCode == code && _matches.isNotEmpty) return;
    if (_currentCode != code) {
      _matches = [];
    }
    _currentCode = code;
    _matchesSubscription?.cancel();
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _matchesSubscription = repository.watchCompetitionMatches(code).listen(
      (data) {
        _matches = data;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (Object error) {
        _isLoading = false;
        _errorMessage = error.toString();
        notifyListeners();
      },
    );
  }

  Future<void> fetchCompetitionMatches(
    String code, {
    bool forceRefresh = false,
  }) async {
    subscribeToCompetitionMatches(code, forceRefresh: forceRefresh);
  }

  @override
  void dispose() {
    _competitionsSubscription?.cancel();
    _matchesSubscription?.cancel();
    super.dispose();
  }
}
