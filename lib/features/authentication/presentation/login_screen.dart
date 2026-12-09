import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/cyber_colors.dart';
import '../../../data/models/user_role.dart';
import '../../../data/repositories/auth_repository.dart';
import 'auth_recovery_sheets.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final isLoading = session.isLoading;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 24),
            Text(
              'AKSES TERMINAL',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 6),
            const Text('Masuk menggunakan akun kampus atau coba Mode Demo.'),
            const SizedBox(height: 24),
            TextField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email Kampus'),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _passCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Kata Sandi'),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: isLoading
                  ? null
                  : () => ref
                        .read(sessionProvider.notifier)
                        .login(_emailCtrl.text, _passCtrl.text),
              child: Text(isLoading ? 'MEMVERIFIKASI...' : 'MASUK'),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: CyberColors.secondaryBlack,
                    builder: (_) => const RegisterCustomerSheet(),
                  ),
                  child: const Text(
                    'Daftar Akun',
                    style: TextStyle(color: CyberColors.electricCyan),
                  ),
                ),
                TextButton(
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: CyberColors.secondaryBlack,
                    builder: (_) => const ForgotPasswordSheet(),
                  ),
                  child: const Text(
                    'Lupa Kata Sandi?',
                    style: TextStyle(color: CyberColors.secondaryText),
                  ),
                ),
              ],
            ),
            if (session.hasError) ...[
              const SizedBox(height: 12),
              Text(
                '${session.error}',
                style: const TextStyle(color: CyberColors.cyberRed),
              ),
            ],
            const SizedBox(height: 24),
            const Divider(color: CyberColors.borderGlow),
            const SizedBox(height: 12),
            const Text(
              'AKSES CEPAT MODE DEMO (TANPA KREDENSIAL SERVER)',
              style: TextStyle(
                color: CyberColors.neonOrange,
                fontWeight: FontWeight.w700,
                fontSize: 12,
                letterSpacing: 1.1,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                OutlinedButton(
                  onPressed: isLoading
                      ? null
                      : () => ref
                            .read(sessionProvider.notifier)
                            .loginDemo(UserRole.customer),
                  child: const Text('Demo Mahasiswa'),
                ),
                OutlinedButton(
                  onPressed: isLoading
                      ? null
                      : () => ref
                            .read(sessionProvider.notifier)
                            .loginDemo(UserRole.vendor),
                  child: const Text('Demo Vendor'),
                ),
                OutlinedButton(
                  onPressed: isLoading
                      ? null
                      : () => ref
                            .read(sessionProvider.notifier)
                            .loginDemo(UserRole.administrator),
                  child: const Text('Demo Admin'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
