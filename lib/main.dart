import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scora/app/core/services/ad_service.dart';
import 'package:scora/app/core/services/notification_service.dart';

import 'app.dart';
import 'app/core/services/crashlytics_service.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  if (!kIsWeb) {
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: 50 * 1024 * 1024,
    );
  }

  await CrashlyticsService.instance.initialize();
  await NotificationService.instance.initialize();
  await AdService.instance.initialize();
  runApp(const App());
}
