// lib/features/splash/presentation/splash_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_env.dart';
import '../../../core/theme/cyber_colors.dart';
import '../../../core/theme/cyber_effects.dart';
import '../../../data/models/user_role.dart';
import '../../../data/repositories/auth_repository.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      final user = ref.read(sessionProvider).valueOrNull;
      if (user == null) {
        context.go('/onboarding');
        return;
      }
      context.go(switch (user.role) {
        UserRole.customer => '/customer/home',
        UserRole.vendor => '/vendor/dashboard',
        UserRole.administrator => '/admin/overview',
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return CrtScanlineOverlay(
      child: Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: CyberColors.cyberRed.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: CyberColors.cyberRed),
                ),
                child: Text(
                  AppEnv.isDemoMode
                      ? 'SYSTEM // DEMO MODE'
                      : 'SYSTEM // ONLINE',
                  style: const TextStyle(
                    color: CyberColors.cyberRed,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                    fontSize: 11,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'SMART CANTEEN',
                style: Theme.of(context).textTheme.displayLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'YOUR CAMPUS. YOUR FOOD. YOUR UNIVERSE.',
                style: TextStyle(
                  color: CyberColors.electricCyan,
                  letterSpacing: 1.4,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
