import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/app_state.dart';
import '../controllers/auth_controller.dart';
import '../widgets/dojo_auth_branding.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();
    _navigationTimer = Timer(const Duration(milliseconds: 1100), () {
      if (mounted) {
        final authState = ref.read(authControllerProvider);
        ref
            .read(appStageProvider.notifier)
            .setStage(
              authState.isAuthenticated ? AppStage.home : AppStage.login,
            );
      }
    });
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DojoAuthColors.ink,
      body: Stack(
        children: [
          const Positioned.fill(child: ColoredBox(color: DojoAuthColors.ink)),
          Positioned(
            left: -86,
            bottom: 26,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: DojoAuthColors.crimsonGlow,
                    blurRadius: 170,
                    spreadRadius: 18,
                  ),
                ],
              ),
              child: const SizedBox(width: 180, height: 180),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(34, 34, 34, 48),
              child: Column(
                children: [
                  const Spacer(flex: 5),
                  const DojoDeskSeal(size: 112),
                  const SizedBox(height: 28),
                  Text(
                    'DojoDesk',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0,
                      height: 1,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Manage your dojo with discipline.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const Spacer(flex: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: const LinearProgressIndicator(
                      minHeight: 4,
                      value: 0.68,
                      color: DojoAuthColors.crimson,
                      backgroundColor: DojoAuthColors.line,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
