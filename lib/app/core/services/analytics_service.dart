import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';

class AnalyticsService {
  AnalyticsService._();

  static final AnalyticsService instance = AnalyticsService._();

  FirebaseAnalytics? _analyticsInstance;

  FirebaseAnalytics? get _analytics {
    if (Firebase.apps.isEmpty) return null;
    return _analyticsInstance ??= FirebaseAnalytics.instance;
  }

  NavigatorObserver? get navigatorObserver {
    if (_analytics == null) return null;

    return FirebaseAnalyticsObserver(analytics: _analytics!);
  }

  Future<void> setUserId(String? userId) async {
    try {
      await _analytics!.setUserId(id: userId);
    } catch (e) {
      debugPrint('[AnalyticsService] Failed to set user id: $e');
    }
  }

  Future<void> logMatchClick({
    required int matchId,
    required String homeTeam,
    required String awayTeam,
    required String competitionCode,
    required String status,
  }) async {
    await _analytics?.logEvent(
      name: 'match_click',
      parameters: {
        'match_id': matchId,
        'home_team': homeTeam,
        'away_team': awayTeam,
        'competition_code': competitionCode,
        'status': status,
      },
    );
  }
}
