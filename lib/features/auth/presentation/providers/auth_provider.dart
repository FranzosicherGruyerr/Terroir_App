import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../data/auth_repository.dart';

class AuthProvider with ChangeNotifier {
  final AuthRepository _authRepository;
  bool _isLoading = false;
  bool _isLoggedIn = false;
  String? _currentUserRole;
  String? _currentUsername;

  AuthProvider(this._authRepository) {
    // Check if user is already logged in
    _checkAuthState();
  }

  // Getters
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;
  String? get currentUserRole => _currentUserRole;
  String? get currentUsername => _currentUsername;
  User? get currentUser => _authRepository.currentUser;

  /// Check authentication state on app start
  Future<void> _checkAuthState() async {
    _isLoading = true;
    notifyListeners();

    try {
      if (_authRepository.currentSession != null) {
        final profile = await _authRepository.getCurrentUserProfile();
        if (profile != null) {
          _isLoggedIn = true;
          _currentUserRole = profile['role'] as String?;
          _currentUsername = profile['username'] as String?;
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
          _currentUserRole = profile['role'] as String?;
          _currentUsername = profile['username'] as String?;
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
        _isLoggedIn = true;
        _currentUserRole = role;
        _currentUsername = username;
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
      _currentUserRole = null;
      _currentUsername = null;
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
