import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final SupabaseClient supabaseClient;

  AuthRepositoryImpl(this.supabaseClient);

  @override
  Future<User> signIn(String email, String password) async {
    final response = await supabaseClient.auth.signInWithPassword(
      email: email,
      password: password,
    );
    final user = response.user;
    if (user == null) throw Exception('Login failed');

    // Assume role is stored in user metadata or a separate table
    // For simplicity, default to consumer, adjust as needed
    final role = user.userMetadata?['role'] ?? 'consumer';
    return UserModel(id: user.id, email: user.email!, role: role);
  }

  @override
  Future<User> signUp(String email, String password, String role) async {
    final response = await supabaseClient.auth.signUp(
      email: email,
      password: password,
      data: {'role': role},
    );
    final user = response.user;
    if (user == null) throw Exception('Signup failed');
    return UserModel(id: user.id, email: user.email!, role: role);
  }

  @override
  Future<void> signOut() async {
    await supabaseClient.auth.signOut();
  }

  @override
  Future<User?> getCurrentUser() async {
    final user = supabaseClient.auth.currentUser;
    if (user == null) return null;
    final role = user.userMetadata?['role'] ?? 'consumer';
    return UserModel(id: user.id, email: user.email!, role: role);
  }
}