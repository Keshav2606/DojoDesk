import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/supabase_config.dart';
import '../../../core/providers/supabase_providers.dart';
import '../data/auth_repository.dart';

enum AuthSubmissionStatus { idle, loading, success, failure }

const _unset = Object();

class AuthState {
  const AuthState({
    required this.status,
    this.session,
    this.errorMessage,
    this.successMessage,
    this.isPasswordRecovery = false,
  });

  const AuthState.idle({Session? session})
    : this(status: AuthSubmissionStatus.idle, session: session);

  final AuthSubmissionStatus status;
  final Session? session;
  final String? errorMessage;
  final String? successMessage;
  final bool isPasswordRecovery;

  bool get isLoading => status == AuthSubmissionStatus.loading;
  bool get isAuthenticated => session != null;

  AuthState copyWith({
    AuthSubmissionStatus? status,
    Object? session = _unset,
    Object? errorMessage = _unset,
    Object? successMessage = _unset,
    bool? isPasswordRecovery,
  }) {
    return AuthState(
      status: status ?? this.status,
      session: session == _unset ? this.session : session as Session?,
      errorMessage: errorMessage == _unset
          ? this.errorMessage
          : errorMessage as String?,
      successMessage: successMessage == _unset
          ? this.successMessage
          : successMessage as String?,
      isPasswordRecovery: isPasswordRecovery ?? this.isPasswordRecovery,
    );
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(supabaseClientProvider));
});

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);

class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    final repository = ref.watch(authRepositoryProvider);
    final subscription = repository.authStateChanges?.listen((data) {
      if (data.event == AuthChangeEvent.passwordRecovery) {
        state = state.copyWith(
          status: AuthSubmissionStatus.idle,
          session: data.session,
          errorMessage: null,
          successMessage: 'Enter a new password to finish recovery.',
          isPasswordRecovery: true,
        );
        return;
      }

      if (data.event == AuthChangeEvent.signedOut) {
        state = state.copyWith(session: null, isPasswordRecovery: false);
        return;
      }

      if (data.session != null) {
        state = state.copyWith(session: data.session);
      }
    }, onError: (_) {});

    ref.onDispose(() => subscription?.cancel());

    return AuthState.idle(session: repository.currentSession);
  }

  Future<bool> signIn({required String email, required String password}) async {
    final repository = ref.read(authRepositoryProvider);
    state = state.copyWith(
      status: AuthSubmissionStatus.loading,
      errorMessage: null,
      successMessage: null,
      isPasswordRecovery: false,
    );

    try {
      final response = await repository.signIn(
        email: email,
        password: password,
      );
      state = AuthState(
        status: AuthSubmissionStatus.success,
        session: response.session,
      );
      return response.session != null;
    } on AuthException catch (error) {
      state = state.copyWith(
        status: AuthSubmissionStatus.failure,
        errorMessage: error.message,
      );
      return false;
    } catch (error) {
      state = state.copyWith(
        status: AuthSubmissionStatus.failure,
        errorMessage: 'Unable to sign in. Please try again.',
      );
      return false;
    }
  }

  Future<bool> requestPasswordReset({required String email}) async {
    final repository = ref.read(authRepositoryProvider);
    final normalizedEmail = email.trim();

    if (normalizedEmail.isEmpty) {
      state = state.copyWith(
        status: AuthSubmissionStatus.failure,
        errorMessage: 'Enter your email address to reset your password.',
        successMessage: null,
      );
      return false;
    }

    state = state.copyWith(
      status: AuthSubmissionStatus.loading,
      errorMessage: null,
      successMessage: null,
    );

    try {
      await repository.requestPasswordReset(
        email: normalizedEmail,
        redirectTo: SupabaseConfig.passwordRecoveryRedirectUrl,
      );
      state = state.copyWith(
        status: AuthSubmissionStatus.success,
        errorMessage: null,
        successMessage:
            'If this email is registered, Supabase will send a password reset link.',
      );
      return true;
    } on AuthException catch (error) {
      state = state.copyWith(
        status: AuthSubmissionStatus.failure,
        errorMessage: error.message,
        successMessage: null,
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        status: AuthSubmissionStatus.failure,
        errorMessage: 'Unable to send reset link. Please try again.',
        successMessage: null,
      );
      return false;
    }
  }

  Future<bool> updateRecoveredPassword(String password) async {
    final repository = ref.read(authRepositoryProvider);

    if (password.length < 8) {
      state = state.copyWith(
        status: AuthSubmissionStatus.failure,
        errorMessage: 'Password must be at least 8 characters.',
        successMessage: null,
      );
      return false;
    }

    state = state.copyWith(
      status: AuthSubmissionStatus.loading,
      errorMessage: null,
      successMessage: null,
    );

    try {
      await repository.updatePassword(password);
      await repository.signOut();
      state = const AuthState(
        status: AuthSubmissionStatus.success,
        successMessage: 'Password updated. Sign in with your new password.',
      );
      return true;
    } on AuthException catch (error) {
      state = state.copyWith(
        status: AuthSubmissionStatus.failure,
        errorMessage: error.message,
        successMessage: null,
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        status: AuthSubmissionStatus.failure,
        errorMessage: 'Unable to update password. Please try again.',
        successMessage: null,
      );
      return false;
    }
  }

  void leavePasswordRecovery() {
    state = state.copyWith(
      status: AuthSubmissionStatus.idle,
      errorMessage: null,
      successMessage: null,
      isPasswordRecovery: false,
    );
  }

  Future<void> signOut() async {
    try {
      await ref.read(authRepositoryProvider).signOut();
    } finally {
      state = const AuthState.idle();
    }
  }
}
