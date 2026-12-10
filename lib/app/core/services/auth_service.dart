import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:scora/app/core/services/analytics_service.dart';

/// In-memory dummy authentication service mirroring score_app's AuthService API.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final Duration simulatedLatency;

  String? _userId;
  String? _userEmail;
  String? _displayName;
  final StreamController<String?> _authStateController =
      StreamController<String?>.broadcast();

  AuthService({this.simulatedLatency = const Duration(milliseconds: 350)});

  Stream<String?> get authStateChanges => _authStateController.stream;
  String? get currentUserId => _userId;
  String? get currentUserEmail => _userEmail;
  String? get currentUserDisplayName => _displayName;
  bool get isAuthenticated => _userId != null;

  Future<bool> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final cleanEmail = email.trim();
      if (password.length < 6) {
        throw Exception('Password must be at least 6 characters.');
      }

      final result = await _auth.signInWithEmailAndPassword(
        email: cleanEmail,
        password: password,
      );

      _userId = result.user?.uid;
      _userEmail = result.user?.email;
      _displayName = result.user?.displayName;
      _authStateController.add(_userId);
      AnalyticsService.instance.setUserId(_userId);
      return true;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
          debugPrint('No user found with this email.');
          break;
        case 'wrong-password':
          debugPrint('Incorrect password for this user.');
          break;
        case 'invalid-email':
          debugPrint('The email address is not valid.');
          break;
        case 'network-request-failed':
          debugPrint('Check your internet connection.');
          break;
        default:
          debugPrint('An unexpected error occurred: ${e.code}');
      }
      return false;
    } catch (e) {
      debugPrint('Error signing in: $e');
      return false;
    }
  }

  Future<bool> signUpWithEmailAndPassword({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      final cleanEmail = email.trim();
      if (password.length < 6) {
        throw Exception('Password must be at least 6 characters.');
      }

      final result = await _auth.createUserWithEmailAndPassword(
        email: cleanEmail,
        password: password,
      );

      User? user = result.user;
      if (user != null) {
        await user.updateDisplayName(displayName);
      }

      _userId = user?.uid;
      _userEmail = user?.email;
      _displayName = user?.displayName;
      _authStateController.add(_userId);
      AnalyticsService.instance.setUserId(_userId);
      return true;
    } on FirebaseAuthException catch (e) {
      // Handle specific error codes
      if (e.code == 'weak-password') {
        debugPrint('The password provided is too weak.');
      } else if (e.code == 'email-already-in-use') {
        debugPrint('An account already exists with that email.');
      }
      return false;
    } catch (e) {
      debugPrint(e.toString());
      return false;
    }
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
