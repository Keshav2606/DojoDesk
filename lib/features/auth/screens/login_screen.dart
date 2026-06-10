import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/app_state.dart';
import '../controllers/auth_controller.dart';
import '../widgets/dojo_auth_branding.dart';

enum _AuthPanelMode { signIn, forgotPassword }

ButtonStyle _authPrimaryButtonStyle() {
  return ElevatedButton.styleFrom(
    backgroundColor: DojoAuthColors.crimson,
    foregroundColor: Colors.white,
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    textStyle: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: 0),
  );
}

ButtonStyle _authTextButtonStyle() {
  return TextButton.styleFrom(
    foregroundColor: const Color(0xFFFF3B30),
    textStyle: const TextStyle(fontWeight: FontWeight.w800),
  );
}

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController(text: 'sensei@dodesk.com');
  final _passwordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  _AuthPanelMode _panelMode = _AuthPanelMode.signIn;
  String? _passwordValidationError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isPasswordRecovery = authState.isPasswordRecovery;
    final title = isPasswordRecovery
        ? 'Set new password'
        : switch (_panelMode) {
            _AuthPanelMode.signIn => 'Welcome back, Sensei',
            _AuthPanelMode.forgotPassword => 'Reset password',
          };
    final subtitle = isPasswordRecovery
        ? 'Choose a secure password for your dojo account.'
        : switch (_panelMode) {
            _AuthPanelMode.signIn => 'Sign in to manage your dojo.',
            _AuthPanelMode.forgotPassword =>
              'We will email you a Supabase recovery link.',
          };
    final panel = isPasswordRecovery
        ? _NewPasswordPanel(
            newPasswordController: _newPasswordController,
            confirmPasswordController: _confirmPasswordController,
            isLoading: authState.isLoading,
            errorMessage: _passwordValidationError ?? authState.errorMessage,
            successMessage: authState.successMessage,
            onUpdatePassword: _handleUpdateRecoveredPassword,
            onBackToLogin: _handleBackToLogin,
          )
        : switch (_panelMode) {
            _AuthPanelMode.signIn => _LoginPanel(
              emailController: _emailController,
              passwordController: _passwordController,
              isLoading: authState.isLoading,
              errorMessage: authState.errorMessage,
              successMessage: authState.successMessage,
              onLogin: _handleLogin,
              onForgotPassword: _showForgotPassword,
            ),
            _AuthPanelMode.forgotPassword => _ForgotPasswordPanel(
              emailController: _emailController,
              isLoading: authState.isLoading,
              errorMessage: authState.errorMessage,
              successMessage: authState.successMessage,
              onSendResetLink: _handleSendResetLink,
              onBackToLogin: _handleBackToLogin,
            ),
          };

    return Scaffold(
      backgroundColor: DojoAuthColors.ink,
      body: Stack(
        children: [
          const Positioned.fill(child: ColoredBox(color: DojoAuthColors.ink)),
          Positioned(
            top: -84,
            right: -78,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: DojoAuthColors.crimsonGlow.withValues(alpha: 0.95),
                    blurRadius: 190,
                    spreadRadius: 52,
                  ),
                ],
              ),
              child: const SizedBox(width: 210, height: 210),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 42, 24, 32),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 390),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const DojoSunMark(),
                      const SizedBox(height: 34),
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        subtitle,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: Colors.white.withValues(alpha: 0.58),
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                      const SizedBox(height: 34),
                      panel,
                      const SizedBox(height: 28),
                      Text(
                        'DojoDesk v1.0 - Built for Senseis',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.54),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleLogin() async {
    FocusScope.of(context).unfocus();

    final signedIn = await ref
        .read(authControllerProvider.notifier)
        .signIn(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );

    if (!mounted) return;

    if (signedIn) {
      ref.read(appStageProvider.notifier).setStage(AppStage.home);
    }
  }

  Future<void> _handleSendResetLink() async {
    FocusScope.of(context).unfocus();

    await ref
        .read(authControllerProvider.notifier)
        .requestPasswordReset(email: _emailController.text);
  }

  Future<void> _handleUpdateRecoveredPassword() async {
    FocusScope.of(context).unfocus();

    final password = _newPasswordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (password != confirmPassword) {
      setState(() {
        _passwordValidationError = 'Passwords do not match.';
      });
      return;
    }

    setState(() {
      _passwordValidationError = null;
    });

    final updated = await ref
        .read(authControllerProvider.notifier)
        .updateRecoveredPassword(password);

    if (!mounted || !updated) return;

    _newPasswordController.clear();
    _confirmPasswordController.clear();
    setState(() {
      _panelMode = _AuthPanelMode.signIn;
    });
  }

  void _showForgotPassword() {
    ref.read(authControllerProvider.notifier).leavePasswordRecovery();
    setState(() {
      _panelMode = _AuthPanelMode.forgotPassword;
      _passwordValidationError = null;
    });
  }

  Future<void> _handleBackToLogin() async {
    final authState = ref.read(authControllerProvider);
    if (authState.isPasswordRecovery) {
      await ref.read(authControllerProvider.notifier).signOut();
    } else {
      ref.read(authControllerProvider.notifier).leavePasswordRecovery();
    }

    if (!mounted) return;

    setState(() {
      _panelMode = _AuthPanelMode.signIn;
      _passwordValidationError = null;
    });
  }
}

class _LoginPanel extends StatelessWidget {
  const _LoginPanel({
    required this.emailController,
    required this.passwordController,
    required this.isLoading,
    required this.onLogin,
    required this.onForgotPassword,
    this.errorMessage,
    this.successMessage,
  });

  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool isLoading;
  final String? errorMessage;
  final String? successMessage;
  final VoidCallback onLogin;
  final VoidCallback onForgotPassword;

  @override
  Widget build(BuildContext context) {
    return _AuthPanelFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _AuthFieldLabel('Sensei Email'),
          const SizedBox(height: 10),
          _AuthTextField(
            controller: emailController,
            hint: 'sensei@dodesk.com',
            icon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 20),
          const _AuthFieldLabel('Password'),
          const SizedBox(height: 10),
          _AuthTextField(
            controller: passwordController,
            hint: '••••••••••••',
            icon: Icons.lock_outline,
            obscureText: true,
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: isLoading ? null : onForgotPassword,
              style: _authTextButtonStyle(),
              child: const Text('Forgot Password?'),
            ),
          ),
          if (errorMessage != null) ...[
            const SizedBox(height: 10),
            _AuthStatusMessage(message: errorMessage!, isError: true),
          ],
          if (successMessage != null) ...[
            const SizedBox(height: 10),
            _AuthStatusMessage(message: successMessage!, isError: false),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: isLoading ? null : onLogin,
              style: _authPrimaryButtonStyle(),
              child: isLoading
                  ? const _AuthButtonLoader()
                  : const Text('Login to Dojo'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ForgotPasswordPanel extends StatelessWidget {
  const _ForgotPasswordPanel({
    required this.emailController,
    required this.isLoading,
    required this.onSendResetLink,
    required this.onBackToLogin,
    this.errorMessage,
    this.successMessage,
  });

  final TextEditingController emailController;
  final bool isLoading;
  final VoidCallback onSendResetLink;
  final VoidCallback onBackToLogin;
  final String? errorMessage;
  final String? successMessage;

  @override
  Widget build(BuildContext context) {
    return _AuthPanelFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _AuthFieldLabel('Sensei Email'),
          const SizedBox(height: 10),
          _AuthTextField(
            controller: emailController,
            hint: 'sensei@dodesk.com',
            icon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
          ),
          if (errorMessage != null) ...[
            const SizedBox(height: 14),
            _AuthStatusMessage(message: errorMessage!, isError: true),
          ],
          if (successMessage != null) ...[
            const SizedBox(height: 14),
            _AuthStatusMessage(message: successMessage!, isError: false),
          ],
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: isLoading ? null : onSendResetLink,
              style: _authPrimaryButtonStyle(),
              child: isLoading
                  ? const _AuthButtonLoader()
                  : const Text('Send Reset Link'),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: TextButton(
              onPressed: isLoading ? null : onBackToLogin,
              style: _authTextButtonStyle(),
              child: const Text('Back to Login'),
            ),
          ),
        ],
      ),
    );
  }
}

class _NewPasswordPanel extends StatelessWidget {
  const _NewPasswordPanel({
    required this.newPasswordController,
    required this.confirmPasswordController,
    required this.isLoading,
    required this.onUpdatePassword,
    required this.onBackToLogin,
    this.errorMessage,
    this.successMessage,
  });

  final TextEditingController newPasswordController;
  final TextEditingController confirmPasswordController;
  final bool isLoading;
  final VoidCallback onUpdatePassword;
  final VoidCallback onBackToLogin;
  final String? errorMessage;
  final String? successMessage;

  @override
  Widget build(BuildContext context) {
    return _AuthPanelFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _AuthFieldLabel('New Password'),
          const SizedBox(height: 10),
          _AuthTextField(
            controller: newPasswordController,
            hint: 'At least 8 characters',
            icon: Icons.lock_reset_outlined,
            obscureText: true,
          ),
          const SizedBox(height: 20),
          const _AuthFieldLabel('Confirm Password'),
          const SizedBox(height: 10),
          _AuthTextField(
            controller: confirmPasswordController,
            hint: 'Repeat new password',
            icon: Icons.lock_outline,
            obscureText: true,
          ),
          if (errorMessage != null) ...[
            const SizedBox(height: 14),
            _AuthStatusMessage(message: errorMessage!, isError: true),
          ],
          if (successMessage != null) ...[
            const SizedBox(height: 14),
            _AuthStatusMessage(message: successMessage!, isError: false),
          ],
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: isLoading ? null : onUpdatePassword,
              style: _authPrimaryButtonStyle(),
              child: isLoading
                  ? const _AuthButtonLoader()
                  : const Text('Update Password'),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: TextButton(
              onPressed: isLoading ? null : onBackToLogin,
              style: _authTextButtonStyle(),
              child: const Text('Back to Login'),
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthPanelFrame extends StatelessWidget {
  const _AuthPanelFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
      decoration: BoxDecoration(
        color: DojoAuthColors.panelSoft.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: DojoAuthColors.crimsonBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0xAA060606),
            blurRadius: 34,
            offset: Offset(0, 22),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _AuthStatusMessage extends StatelessWidget {
  const _AuthStatusMessage({required this.message, required this.isError});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    return Text(
      message,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: isError ? const Color(0xFFFF8A80) : const Color(0xFF8BE28B),
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _AuthButtonLoader extends StatelessWidget {
  const _AuthButtonLoader();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 18,
      height: 18,
      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
    );
  }
}

class _AuthFieldLabel extends StatelessWidget {
  const _AuthFieldLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: Colors.white,
        fontWeight: FontWeight.w900,
      ),
    );
  }
}

class _AuthTextField extends StatelessWidget {
  const _AuthTextField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscureText = false,
    this.keyboardType,
  });

  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscureText;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: Colors.white.withValues(alpha: 0.48),
          fontWeight: FontWeight.w700,
        ),
        prefixIcon: Icon(icon, color: DojoAuthColors.gold, size: 20),
        suffixIcon: obscureText
            ? Icon(
                Icons.visibility_off_outlined,
                color: Colors.white.withValues(alpha: 0.54),
                size: 20,
              )
            : null,
        filled: true,
        fillColor: DojoAuthColors.field,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.10)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.10)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: DojoAuthColors.gold),
        ),
      ),
    );
  }
}
