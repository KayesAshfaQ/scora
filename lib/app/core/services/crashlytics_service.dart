import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

class CrashlyticsService {
  CrashlyticsService._();

  static final CrashlyticsService instance = CrashlyticsService._();

  FirebaseCrashlytics? _crashlyticsInstance;

  FirebaseCrashlytics? get _crashlytics {
    if (kIsWeb || Firebase.apps.isEmpty) return null;
    return _crashlyticsInstance ??= FirebaseCrashlytics.instance;
  }

  Future<void> initialize({bool enableInDebug = true}) async {
    try {
      _crashlytics?.setCrashlyticsCollectionEnabled(
        enableInDebug || !kDebugMode,
      );

      // Pass all uncaught "fatal" errors from the framework to Crashlytics
      final previousError = FlutterError.onError;
      FlutterError.onError = (errorDetails) {
        previousError?.call(errorDetails);
        _crashlytics?.recordFlutterFatalError(errorDetails);
      };

      // Pass all uncaught asynchronous errors that aren't handled by the Flutter framework to Crashlytics
      PlatformDispatcher.instance.onError = (error, stack) {
        _crashlytics?.recordError(error, stack, fatal: true);
        return true;
      };

      debugPrint('[CrashlyticsService] initialized (debug=$enableInDebug)');
    } catch (e) {
      debugPrint('[CrashlyticsService] failed to initialize: $e');
    }
  }
}
