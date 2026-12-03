import 'dart:async';

/// In-memory dummy authentication service mirroring score_app's AuthService API.
class AuthService {
  final Duration simulatedLatency;

  String? _userId;
  String? _userEmail;
  String? _displayName;
  final StreamController<String?> _authStateController =
      StreamController<String?>.broadcast();

  AuthService({
    this.simulatedLatency = const Duration(milliseconds: 350),
  });

  Stream<String?> get authStateChanges => _authStateController.stream;
  String? get currentUserId => _userId;
  String? get currentUserEmail => _userEmail;
  String? get currentUserDisplayName => _displayName;
  bool get isAuthenticated => _userId != null;

  Future<bool> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    final cleanEmail = email.trim();
    if (password.length < 6) {
      throw Exception('Password must be at least 6 characters.');
    }
    if (cleanEmail.toLowerCase() == 'error@scora.com') {
      throw Exception('Invalid email or password.');
    }

    _userId = 'dummy_user_${cleanEmail.hashCode.abs()}';
    _userEmail = cleanEmail;
    _displayName = cleanEmail.split('@').first;
    _authStateController.add(_userId);
    return true;
  }

  Future<bool> signUpWithEmailAndPassword({
    required String email,
    required String password,
    String? displayName,
  }) async {
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    final cleanEmail = email.trim();
    if (password.length < 6) {
      throw Exception('Password must be at least 6 characters.');
    }
    if (cleanEmail.toLowerCase() == 'error@scora.com') {
      throw Exception('An account already exists with that email.');
    }

    _userId = 'dummy_user_${cleanEmail.hashCode.abs()}';
    _userEmail = cleanEmail;
    _displayName = (displayName != null && displayName.trim().isNotEmpty)
        ? displayName.trim()
        : cleanEmail.split('@').first;
    _authStateController.add(_userId);
    return true;
  }

  Future<bool> signInWithGoogle() async {
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    _userId = 'google_user_demo';
    _userEmail = 'demo.fan@scora.app';
    _displayName = 'Scora Fan';
    _authStateController.add(_userId);
    return true;
  }

  Future<void> signOut() async {
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(const Duration(milliseconds: 150));
    }
    _userId = null;
    _userEmail = null;
    _displayName = null;
    _authStateController.add(null);
  }

  void dispose() {
    _authStateController.close();
  }
}
