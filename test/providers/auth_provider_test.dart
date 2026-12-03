import 'package:flutter_test/flutter_test.dart';
import 'package:scora/app/core/services/auth_service.dart';
import 'package:scora/app/features/auth/providers/auth_provider.dart';

void main() {
  group('AuthProvider Tests', () {
    late AuthService authService;
    late AuthProvider authProvider;

    setUp(() {
      authService = AuthService(simulatedLatency: Duration.zero);
      authProvider = AuthProvider(authService: authService);
    });

    tearDown(() {
      authProvider.dispose();
      authService.dispose();
    });

    test('initial state is unauthenticated and not loading', () {
      expect(authProvider.isLoading, isFalse);
      expect(authProvider.isAuthenticated, isFalse);
      expect(authProvider.errorMessage, isNull);
      expect(authProvider.currentUserEmail, isNull);
    });

    test('signIn succeeds with valid credentials', () async {
      final success = await authProvider.signIn('fan@scora.com', 'password123');

      expect(success, isTrue);
      expect(authProvider.isAuthenticated, isTrue);
      expect(authProvider.currentUserEmail, equals('fan@scora.com'));
      expect(authProvider.errorMessage, isNull);
    });

    test('signIn fails for error@scora.com and clearError clears message', () async {
      final success = await authProvider.signIn('error@scora.com', 'password123');

      expect(success, isFalse);
      expect(authProvider.isAuthenticated, isFalse);
      expect(authProvider.errorMessage, isNotNull);

      authProvider.clearError();
      expect(authProvider.errorMessage, isNull);
    });

    test('signInWithGoogle authenticates demo user', () async {
      final success = await authProvider.signInWithGoogle();

      expect(success, isTrue);
      expect(authProvider.isAuthenticated, isTrue);
      expect(authProvider.currentUserEmail, equals('demo.fan@scora.app'));
    });

    test('signUp authenticates user with displayName', () async {
      final success = await authProvider.signUp(
        'newfan@scora.com',
        'secret123',
        displayName: 'Alex Morgan',
      );

      expect(success, isTrue);
      expect(authProvider.isAuthenticated, isTrue);
      expect(authProvider.currentUserDisplayName, equals('Alex Morgan'));
    });

    test('signOut clears authenticated state', () async {
      await authProvider.signIn('fan@scora.com', 'password123');
      expect(authProvider.isAuthenticated, isTrue);

      await authProvider.signOut();
      expect(authProvider.isAuthenticated, isFalse);
      expect(authProvider.currentUserEmail, isNull);
    });
  });
}
