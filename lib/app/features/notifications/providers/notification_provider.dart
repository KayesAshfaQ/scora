import 'package:flutter/foundation.dart';
import 'package:scora/app/core/services/notification_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// In-memory notification subscription state for matches, competitions, and all-goals channel.
class NotificationProvider extends ChangeNotifier {
  final NotificationService _service = NotificationService.instance;

  static const String _keyMatches = 'notif_subs_matches';
  static const String _keyCompetitions = 'notif_subs_competitions';
  static const String _keyAllGoals = 'notif_subs_all_goals';

  final Set<int> _subscribedMatchIds = {};
  final Set<String> _subscribedCompetitionCodes = {};
  bool _allGoalsEnabled = false;
  bool _isLoaded = false;

  Set<int> get subscribedMatchIds => Set.unmodifiable(_subscribedMatchIds);
  Set<String> get subscribedCompetitionCodes =>
      Set.unmodifiable(_subscribedCompetitionCodes);
  bool get allGoalsEnabled => _allGoalsEnabled;
  bool get isLoaded => _isLoaded;

  bool isMatchSubscribed(int matchId) => _subscribedMatchIds.contains(matchId);

  bool isCompetitionSubscribed(String code) =>
      _subscribedCompetitionCodes.contains(code.toUpperCase());

  Future<void> loadPreference() async {
    try {
      final pref = await SharedPreferences.getInstance();

      final matchList = pref.getStringList(_keyMatches) ?? [];
      for (final idStr in matchList) {
        final id = int.tryParse(idStr);
        if (id != null) _subscribedMatchIds.add(id);
      }

      final compList = pref.getStringList(_keyCompetitions) ?? [];
      _subscribedCompetitionCodes.addAll(compList.map((e) => e.toUpperCase()));

      _allGoalsEnabled = pref.getBool(_keyAllGoals) ?? false;

      /*  _subscribedMatchIds.addAll(
        pref.getStringList(_keyMatches)?.map(int.parse).toSet() ?? {},
      );
      _subscribedCompetitionCodes.addAll(
        pref.getStringList(_keyCompetitions)?.toSet() ?? {},
      );
      _allGoalsEnabled = pref.getBool(_keyAllGoals) ?? false; */
      _isLoaded = true;
      notifyListeners();
    } catch (e) {
      debugPrint('[NotificationProvider] Failed to load pref: $e');
    }
  }

  Future<bool> toggleMatchSubscription(int matchId) async {
    final willSubscribe = !_subscribedMatchIds.contains(matchId);
    if (willSubscribe) {
      await _service.subscribeToMatch(matchId);
      _subscribedMatchIds.add(matchId);
    } else {
      await _service.unsubscribeFromMatch(matchId);
      _subscribedMatchIds.remove(matchId);
    }
    notifyListeners();
    _saveMatches();
    return willSubscribe;
  }

  Future<bool> toggleCompetitionSubscription(String code) async {
    final upper = code.toUpperCase();
    final willSubscribe = !_subscribedCompetitionCodes.contains(upper);
    if (willSubscribe) {
      await _service.subscribeToCompetition(upper);
      _subscribedCompetitionCodes.add(upper);
    } else {
      await _service.unsubscribeFromCompetition(upper);
      _subscribedCompetitionCodes.remove(upper);
    }
    notifyListeners();
    _saveCompetitions();
    return willSubscribe;
  }

  Future<bool> toggleAllGoals() async {
    _allGoalsEnabled = !_allGoalsEnabled;

    if (_allGoalsEnabled) {
      await _service.subscribeToLiveGoals();
    } else {
      await _service.unsubscribeFromLiveGoals();
    }

    notifyListeners();
    _saveAllGoals();
    return _allGoalsEnabled;
  }

  Future<void> _saveMatches() async {
    try {
      final pref = await SharedPreferences.getInstance();
      await pref.setStringList(
        _keyMatches,
        _subscribedMatchIds.map((id) => id.toString()).toList(),
      );
    } catch (e) {
      debugPrint('[NotificationProvider] Failed to save pref: $e');
    }
  }

  Future<void> _saveCompetitions() async {
    try {
      final pref = await SharedPreferences.getInstance();
      await pref.setStringList(
        _keyCompetitions,
        _subscribedCompetitionCodes.toList(),
      );
    } catch (e) {
      debugPrint('[NotificationProvider] Failed to save pref: $e');
    }
  }

  Future<void> _saveAllGoals() async {
    try {
      final pref = await SharedPreferences.getInstance();
      await pref.setBool(_keyAllGoals, _allGoalsEnabled);
    } catch (e) {
      debugPrint('[NotificationProvider] Failed to save pref: $e');
    }
  }
}
