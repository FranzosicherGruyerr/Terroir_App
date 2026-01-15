import 'package:supabase_flutter/supabase_flutter.dart';
import '../domain/entities/user.dart' as domain_user;

class AuthRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Sign up a new user with email, password, username, and role
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String username,
    required String role,
  }) async {
    try {
      // Sign up with Supabase Auth
      final authResponse = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {
          'username': username,
          'role': role,
        },
      );

      return authResponse;
    } catch (e) {
      throw Exception('Erreur lors de l\'inscription: $e');
    }
  }

  /// Sign in with email and password
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    print('Tentative de connexion avec email: ${email.trim()}');
    try {
      final authResponse = await _supabase.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      print('Connexion réussie pour utilisateur: ${authResponse.user?.email}');
      return authResponse;
    } catch (e) {
      print('Erreur Supabase lors de la connexion: $e');
      throw Exception('Erreur lors de la connexion: $e');
    }
  }

  /// Sign out the current user
  Future<void> signOut() async {
    try {
      await _supabase.auth.signOut();
    } catch (e) {
      throw Exception('Erreur lors de la déconnexion: $e');
    }
  }

  /// Get current user profile
  Future<domain_user.User?> getCurrentUserProfile() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        print('Aucun utilisateur connecté trouvé');
        return null;
      }
      print('Récupération du profil pour utilisateur ID: ${user.id}');

      final profile =
          await _supabase.from('profiles').select().eq('id', user.id).single();

      print('Profil trouvé: ${profile}');
      return domain_user.User.fromJson(profile);
    } catch (e) {
      print('Erreur lors de la récupération du profil: $e');
      throw Exception('Erreur lors de la récupération du profil: $e');
    }
  }

  /// Get profile with retry logic for newly created users
  Future<domain_user.User?> getProfileWithRetry(String userId) async {
    for (int i = 0; i < 3; i++) {
      final profile = await _supabase
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();
      if (profile != null) {
        return domain_user.User.fromJson(profile);
      }
      await Future.delayed(const Duration(seconds: 1));
    }
    throw Exception('Profil introuvable après 3 tentatives.');
  }

  /// Get current session
  Session? get currentSession => _supabase.auth.currentSession;

  /// Get current user
  User? get currentUser => _supabase.auth.currentUser;
}
