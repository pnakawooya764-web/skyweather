import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';

class AuthService {
  SupabaseClient get _client =>
      SupabaseService.client ??
      (throw StateError(
        'Supabase is not configured. Copy .env.example to .env and set project credentials.',
      ));
  Stream<AuthState> get authChanges => _client.auth.onAuthStateChange;
  User? get currentUser => SupabaseService.client?.auth.currentUser;

  Future<AuthResponse> register({
    required String email,
    required String password,
    required String fullName,
  }) => _client.auth.signUp(
    email: email.trim(),
    password: password,
    data: {'full_name': fullName.trim()},
  );
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) =>
      _client.auth.signInWithPassword(email: email.trim(), password: password);
  Future<void> logout() => _client.auth.signOut();
  Future<void> requestPasswordReset(String email, {String? redirectTo}) =>
      _client.auth.resetPasswordForEmail(
        email.trim(),
        redirectTo: redirectTo ?? 'skyweather://reset-password',
      );
  Future<UserResponse> updatePassword(String password) =>
      _client.auth.updateUser(UserAttributes(password: password));
  Future<UserResponse> updateEmail(String email) =>
      _client.auth.updateUser(UserAttributes(email: email.trim()));
}
