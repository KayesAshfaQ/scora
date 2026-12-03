import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scora/app/core/theme/theme_provider.dart';
import 'package:scora/app/features/notifications/providers/notification_provider.dart';

void main() {
  group('NotificationProvider & ThemeProvider Tests', () {
    test('NotificationProvider toggles match, competition, and all-goals flags',
        () async {
      final notif = NotificationProvider();

      expect(notif.allGoalsEnabled, isFalse);
      expect(await notif.toggleAllGoals(), isTrue);
      expect(notif.allGoalsEnabled, isTrue);

      expect(notif.isMatchSubscribed(1002), isFalse);
      expect(await notif.toggleMatchSubscription(1002), isTrue);
      expect(notif.isMatchSubscribed(1002), isTrue);

      expect(notif.isCompetitionSubscribed('pl'), isFalse);
      expect(await notif.toggleCompetitionSubscription('pl'), isTrue);
      expect(notif.isCompetitionSubscribed('PL'), isTrue);

      notif.dispose();
    });

    test('ThemeProvider defaults to dark and toggles to light and back', () {
      final theme = ThemeProvider();

      expect(theme.themeMode, equals(ThemeMode.dark));
      expect(theme.isDarkMode, isTrue);

      theme.toggleTheme();
      expect(theme.themeMode, equals(ThemeMode.light));
      expect(theme.isDarkMode, isFalse);

      theme.setThemeMode(ThemeMode.dark);
      expect(theme.isDarkMode, isTrue);

      theme.dispose();
    });
  });
}
