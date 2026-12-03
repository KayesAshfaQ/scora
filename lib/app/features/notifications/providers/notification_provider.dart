import 'package:flutter/foundation.dart';

/// In-memory notification subscription state for matches, competitions, and all-goals channel.
class NotificationProvider extends ChangeNotifier {
  final Set<int> _subscribedMatchIds = {};
  final Set<String> _subscribedCompetitionCodes = {};
  bool _allGoalsEnabled = false;

  Set<int> get subscribedMatchIds => Set.unmodifiable(_subscribedMatchIds);
  Set<String> get subscribedCompetitionCodes =>
      Set.unmodifiable(_subscribedCompetitionCodes);
  bool get allGoalsEnabled => _allGoalsEnabled;

  bool isMatchSubscribed(int matchId) => _subscribedMatchIds.contains(matchId);

  bool isCompetitionSubscribed(String code) =>
      _subscribedCompetitionCodes.contains(code.toUpperCase());

  Future<bool> toggleMatchSubscription(int matchId) async {
    final willSubscribe = !_subscribedMatchIds.contains(matchId);
    if (willSubscribe) {
      _subscribedMatchIds.add(matchId);
    } else {
      _subscribedMatchIds.remove(matchId);
    }
    notifyListeners();
    return willSubscribe;
  }

  Future<bool> toggleCompetitionSubscription(String code) async {
    final upper = code.toUpperCase();
    final willSubscribe = !_subscribedCompetitionCodes.contains(upper);
    if (willSubscribe) {
      _subscribedCompetitionCodes.add(upper);
    } else {
      _subscribedCompetitionCodes.remove(upper);
    }
    notifyListeners();
    return willSubscribe;
  }

  Future<bool> toggleAllGoals() async {
    _allGoalsEnabled = !_allGoalsEnabled;
    notifyListeners();
    return _allGoalsEnabled;
  }
}
