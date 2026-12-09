// lib/features/onboarding/presentation/onboarding_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/cyber_colors.dart';
import '../../../core/theme/cyber_effects.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CrtScanlineOverlay(
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Spacer(),
                Text(
                  'FUEL YOUR DAY.',
                  style: Theme.of(context).textTheme.displayLarge,
                ),
                const SizedBox(height: 12),
                const Text(
                  'YOUR CAMPUS. YOUR FOOD. YOUR UNIVERSE.',
                  style: TextStyle(
                    color: CyberColors.electricCyan,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Jelajahi kantin kampus dalam semesta digital 3D interaktif, '
                  'pesan tanpa antre, dan pantau status pesanan secara real-time.',
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => context.go('/login'),
                    child: const Text('MASUK KE SEMESTA KANTIN'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
