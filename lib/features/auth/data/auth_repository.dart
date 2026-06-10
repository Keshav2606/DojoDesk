import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRepository {
  const AuthRepository(this._client);

  final SupabaseClient? _client;

  bool get isConfigured => _client != null;

  Session? get currentSession => _client?.auth.currentSession;

  Stream<AuthState>? get authStateChanges => _client?.auth.onAuthStateChange;

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    final client = _client;
    if (client == null) {
      throw const AuthException(
        'Supabase is not configured. Pass SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY with --dart-define.',
      );
    }

    return client.auth.signInWithPassword(email: email, password: password);
  }

  Future<void> requestPasswordReset({
    required String email,
    required String redirectTo,
  }) async {
    final client = _client;
    if (client == null) {
      throw const AuthException(
        'Supabase is not configured. Pass SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY with --dart-define.',
      );
    }

    await client.auth.resetPasswordForEmail(email, redirectTo: redirectTo);
  }

  Future<void> updatePassword(String password) async {
    final client = _client;
    if (client == null) {
      throw const AuthException(
        'Supabase is not configured. Pass SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY with --dart-define.',
      );
    }

    await client.auth.updateUser(UserAttributes(password: password));
  }

  Future<void> signOut() async {
    await _client?.auth.signOut();
  }
}
