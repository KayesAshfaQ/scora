import 'package:firebase_core/firebase_core.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app/core/data/mock_live_data_store.dart';
import 'app/core/router/app_router.dart';
import 'app/core/services/auth_service.dart';
import 'app/core/theme/app_theme.dart';
import 'app/core/theme/theme_provider.dart';
import 'app/features/auth/providers/auth_provider.dart';
import 'app/features/competitions/data/competitions_repository.dart';
import 'app/features/competitions/providers/competitions_provider.dart';
import 'app/features/fixtures/data/fixtures_repository.dart';
import 'app/features/fixtures/providers/fixtures_provider.dart';
import 'app/features/match_details/data/match_detail_repository.dart';
import 'app/features/match_details/providers/match_detail_provider.dart';
import 'app/features/notifications/providers/notification_provider.dart';
import 'app/features/standings/data/standings_repository.dart';
import 'app/features/standings/providers/standings_provider.dart';

class App extends StatefulWidget {
  final MockLiveDataStore? store;
  final AuthService? authService;
  final GoRouter? router;

  const App({
    super.key,
    this.store,
    this.authService,
    this.router,
  });

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = widget.router ?? AppRouter.createRouter();
  }

  @override
  void dispose() {
    if (widget.router == null) {
      _router.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        if (widget.store != null)
          Provider<MockLiveDataStore>.value(value: widget.store!)
        else
          Provider<MockLiveDataStore>(
            create: (_) => MockLiveDataStore(),
            dispose: (_, store) => store.dispose(),
          ),
        if (widget.authService != null)
          Provider<AuthService>.value(value: widget.authService!)
        else
          Provider<AuthService>(
            create: (_) => AuthService(),
            dispose: (_, service) => service.dispose(),
          ),
        ProxyProvider<MockLiveDataStore, FixturesRepository>(
          update: (_, store, _) => FixturesRepository(store: store),
        ),
        ProxyProvider<MockLiveDataStore, CompetitionsRepository>(
          update: (_, store, _) => CompetitionsRepository(store: store),
        ),
        ProxyProvider<MockLiveDataStore, StandingsRepository>(
          update: (_, store, _) => StandingsRepository(store: store),
        ),
        ProxyProvider<MockLiveDataStore, MatchDetailRepository>(
          update: (_, store, _) => MatchDetailRepository(store: store),
        ),
        ChangeNotifierProxyProvider<AuthService, AuthProvider>(
          create: (context) =>
              AuthProvider(authService: context.read<AuthService>()),
          update: (_, authService, previous) =>
              previous ?? AuthProvider(authService: authService),
        ),
        ChangeNotifierProxyProvider<FixturesRepository, FixturesProvider>(
          create: (context) =>
              FixturesProvider(repository: context.read<FixturesRepository>()),
          update: (_, repo, previous) =>
              previous ?? FixturesProvider(repository: repo),
        ),
        ChangeNotifierProxyProvider<CompetitionsRepository,
            CompetitionsProvider>(
          create: (context) => CompetitionsProvider(
            repository: context.read<CompetitionsRepository>(),
          ),
          update: (_, repo, previous) =>
              previous ?? CompetitionsProvider(repository: repo),
        ),
        ChangeNotifierProxyProvider<StandingsRepository, StandingsProvider>(
          create: (context) => StandingsProvider(
            repository: context.read<StandingsRepository>(),
          ),
          update: (_, repo, previous) =>
              previous ?? StandingsProvider(repository: repo),
        ),
        ChangeNotifierProxyProvider<MatchDetailRepository,
            MatchDetailProvider>(
          create: (context) => MatchDetailProvider(
            repository: context.read<MatchDetailRepository>(),
          ),
          update: (_, repo, previous) =>
              previous ?? MatchDetailProvider(repository: repo),
        ),
        ChangeNotifierProvider<NotificationProvider>(
          create: (_) => NotificationProvider(),
        ),
        ChangeNotifierProvider<ThemeProvider>(
          create: (_) => ThemeProvider(),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp.router(
            title: 'Scora Live Scores',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            routerConfig: _router,
          );
        },
      ),
    );
  }
}
