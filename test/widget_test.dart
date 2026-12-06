import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scora/app.dart';
import 'package:scora/app/core/data/mock_live_data_store.dart';
import 'package:scora/app/core/router/app_router.dart';
import 'package:scora/app/core/services/auth_service.dart';

void main() {
  testWidgets(
    'Scora renders fixtures, filters leagues, toggles theme, and opens match details',
    (WidgetTester tester) async {
      final store = MockLiveDataStore(
        enableLiveSimulation: false,
        simulatedLatency: Duration.zero,
      );
      final authService = AuthService(simulatedLatency: Duration.zero);
      final router = AppRouter.router;

      await tester.pumpWidget(
        App(store: store, authService: authService, router: router),
      );
      await tester.pumpAndSettle();

      // Fixtures page renders title and matches
      expect(find.text('Scora'), findsOneWidget);
      expect(find.text('Premier League'), findsOneWidget);
      expect(find.text('Arsenal'), findsOneWidget);

      // Theme toggle switches dark -> light
      expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);
      await tester.tap(find.byIcon(Icons.light_mode_outlined));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);

      // Filter by La Liga chip
      await tester.tap(find.textContaining('PD'));
      await tester.pumpAndSettle();
      expect(find.text('La Liga'), findsOneWidget);
      expect(find.text('Premier League'), findsNothing);

      // Reset filter to All
      await tester.tap(find.text('All'));
      await tester.pumpAndSettle();
      expect(find.text('Premier League'), findsOneWidget);

      // Open Match Detail Page for Arsenal vs Chelsea
      await tester.tap(find.text('Arsenal'));
      await tester.pumpAndSettle();
      expect(find.text('Match Details'), findsOneWidget);
      expect(find.text('Match Information'), findsOneWidget);
      expect(find.text('Emirates Stadium'), findsOneWidget);

      // Navigate back to Fixtures
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Scora'), findsOneWidget);

      router.dispose();
      store.dispose();
      authService.dispose();
    },
  );

  testWidgets('SignInPage authenticates and FixturesPage shows profile sheet', (
    WidgetTester tester,
  ) async {
    final store = MockLiveDataStore(
      enableLiveSimulation: false,
      simulatedLatency: Duration.zero,
    );
    final authService = AuthService(simulatedLatency: Duration.zero);
    final router = AppRouter.router;

    await tester.pumpWidget(
      App(store: store, authService: authService, router: router),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.person_outline_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back'), findsOneWidget);
    await tester.tap(find.text('Sign in with Google'));
    await tester.pumpAndSettle();

    // Returned to FixturesPage with signed-in icon
    expect(find.text('Scora'), findsOneWidget);
    expect(find.byIcon(Icons.person), findsOneWidget);

    await tester.tap(find.byIcon(Icons.person));
    await tester.pumpAndSettle();
    expect(find.text('Scora Fan'), findsOneWidget);
    expect(find.text('Sign Out'), findsOneWidget);

    await tester.tap(find.text('Sign Out'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.person_outline_rounded), findsOneWidget);

    router.dispose();
    store.dispose();
    authService.dispose();
  });

  testWidgets(
    'CompetitionDetailPage, StandingsPage, and Notification sheet work',
    (WidgetTester tester) async {
      final store = MockLiveDataStore(
        enableLiveSimulation: false,
        simulatedLatency: Duration.zero,
      );
      final authService = AuthService(simulatedLatency: Duration.zero);
      final router = AppRouter.router();

      await tester.pumpWidget(
        App(store: store, authService: authService, router: router),
      );
      await tester.pumpAndSettle();

      // Open Notification Channels bottom sheet
      await tester.tap(find.byIcon(Icons.notifications_outlined));
      await tester.pumpAndSettle();
      expect(find.text('Notification Channels'), findsOneWidget);
      await tester.tap(find.text('All Live Goals Broadcast'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      // Navigate to CompetitionDetailPage for Premier League
      await tester.tap(find.text('Premier League'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('View Standings'), findsOneWidget);

      // Navigate to StandingsPage
      await tester.tap(find.byTooltip('View Standings'));
      await tester.pumpAndSettle();
      expect(find.text('PL Standings'), findsOneWidget);
      expect(find.text('Pts'), findsOneWidget);

      router.dispose();
      store.dispose();
      authService.dispose();
    },
  );
}
