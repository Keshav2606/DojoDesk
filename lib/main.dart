import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/config/supabase_config.dart';
import 'core/providers/app_state.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/splash_screen.dart';
import 'features/shell/app_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseBootstrap.initializeIfConfigured();

  runApp(const ProviderScope(child: DojoDeskApp()));
}

class DojoDeskApp extends ConsumerWidget {
  const DojoDeskApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appStage = ref.watch(appStageProvider);

    final home = switch (appStage) {
      AppStage.splash => const SplashScreen(),
      AppStage.login => const LoginScreen(),
      AppStage.home => const AppShell(),
    };

    return MaterialApp(
      title: 'Karate Dojo Management',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: home,
    );
  }
}
