import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../data/auth_repository.dart';
import '../../domain/entities/user.dart' as domain_user;

extension AuthExceptionExtensions on AuthException {
  String toFriendlyMessage() {
    switch (message) {
      case 'Invalid login credentials':
        return 'Email ou mot de passe incorrect.';
      case 'Network request failed':
        return 'Problème de connexion réseau. Vérifiez votre internet.';
      case 'Email not confirmed':
        return 'Veuillez confirmer votre adresse email via le lien envoyé.';
      default:
        return 'Une erreur inattendue est survenue. Veuillez réessayer.';
    }
  }
}

class AuthProvider with ChangeNotifier {
  final AuthRepository _authRepository;
  bool _isLoading = false;
  bool _isLoggedIn = false;
  domain_user.User? _currentUser;

  AuthProvider(this._authRepository) {
    // Check if user is already logged in
    _checkAuthState();
  }

  // Getters
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;
  String? get currentUserRole => _currentUser?.role;
  String? get currentUsername => _currentUser?.username;
  User? get currentUser => _authRepository.currentUser;
  domain_user.User? get currentUserProfile => _currentUser;

  /// Check authentication state on app start
  Future<void> _checkAuthState() async {
    _isLoading = true;
    notifyListeners();

    try {
      if (_authRepository.currentSession != null) {
        final profile = await _authRepository.getCurrentUserProfile();
        if (profile != null) {
          _isLoggedIn = true;
          _currentUser = profile;
        }
      }
    } catch (e) {
      // Handle error silently, user not logged in
      _isLoggedIn = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Sign in with email and password
  Future<void> signIn(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _authRepository.signIn(
        email: email,
        password: password,
      );

      if (response.user != null) {
        final profile = await _authRepository.getCurrentUserProfile();
        if (profile != null) {
          _isLoggedIn = true;
          _currentUser = profile;
        } else {
          throw Exception('Compte authentifié mais profil manquant');
        }
      }
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Sign up with email, password, username, and role
  Future<void> signUp({
    required String email,
    required String password,
    required String username,
    required String role,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _authRepository.signUp(
        email: email,
        password: password,
        username: username,
        role: role,
      );

      if (response.user != null) {
        // Wait for profile creation by trigger using retry logic
        final profile =
            await _authRepository.getProfileWithRetry(response.user!.id);

        _isLoggedIn = true;
        _currentUser = profile;
      }
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Sign out
  Future<void> signOut() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authRepository.signOut();
      _isLoggedIn = false;
      _currentUser = null;
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
