import 'package:flutter/material.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/entities/user.dart';

class AuthProvider with ChangeNotifier {
  final AuthRepository authRepository;

  AuthProvider(this.authRepository);

  User? _currentUser;
  bool _isLoading = false;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;

  Future<void> signIn(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      _currentUser = await authRepository.signIn(email, password);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signUp(String email, String password, String role) async {
    _isLoading = true;
    notifyListeners();
    try {
      _currentUser = await authRepository.signUp(email, password, role);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await authRepository.signOut();
    _currentUser = null;
    notifyListeners();
  }

  Future<void> checkCurrentUser() async {
    _currentUser = await authRepository.getCurrentUser();
    notifyListeners();
  }
}