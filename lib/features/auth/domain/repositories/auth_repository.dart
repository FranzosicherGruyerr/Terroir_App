import '../entities/user.dart';

abstract class AuthRepository {
  Future<User> signIn(String email, String password);
  Future<User> signUp(String email, String password, String role);
  Future<void> signOut();
  Future<User?> getCurrentUser();
}