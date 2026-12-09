import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/cyber_colors.dart';
import '../../../data/repositories/auth_repository.dart';

class RegisterCustomerSheet extends ConsumerStatefulWidget {
  const RegisterCustomerSheet({super.key});

  @override
  ConsumerState<RegisterCustomerSheet> createState() =>
      _RegisterCustomerSheetState();
}

class _RegisterCustomerSheetState extends ConsumerState<RegisterCustomerSheet> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _submitting = false;
  String? _statusMsg;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _submitting = true;
      _statusMsg = null;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .registerCustomer(
            fullName: _nameCtrl.text,
            email: _emailCtrl.text,
            password: _passCtrl.text,
          );
      if (!mounted) return;
      setState(() {
        _statusMsg =
            'Pendaftaran berhasil. Silakan cek kotak masuk email untuk verifikasi akun (role otomatis: Pelanggan).';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _statusMsg = 'Gagal mendaftar: $e');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'DAFTAR AKUN KAMPUS',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(labelText: 'Nama Lengkap'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email Kampus'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _passCtrl,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Kata Sandi (min. 6 karakter)',
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _submitting ? null : _submit,
              child: Text(_submitting ? 'MEMPROSES...' : 'BUAT AKUN'),
            ),
          ),
          if (_emailCtrl.text.isNotEmpty)
            TextButton(
              onPressed: () async {
                await ref
                    .read(authRepositoryProvider)
                    .resendVerificationEmail(_emailCtrl.text);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Email verifikasi telah dikirim ulang.'),
                  ),
                );
              },
              child: const Text(
                'Kirim Ulang Email Verifikasi',
                style: TextStyle(color: CyberColors.electricCyan),
              ),
            ),
          if (_statusMsg != null) ...[
            const SizedBox(height: 8),
            Text(
              _statusMsg!,
              style: const TextStyle(color: CyberColors.neonOrange),
            ),
          ],
        ],
      ),
    );
  }
}

class ForgotPasswordSheet extends ConsumerStatefulWidget {
  const ForgotPasswordSheet({super.key});

  @override
  ConsumerState<ForgotPasswordSheet> createState() =>
      _ForgotPasswordSheetState();
}

class _ForgotPasswordSheetState extends ConsumerState<ForgotPasswordSheet> {
  final _emailCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();
  bool _sent = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _newPassCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PULIHKAN KATA SANDI',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email Terdaftar'),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () async {
                await ref
                    .read(authRepositoryProvider)
                    .sendPasswordReset(_emailCtrl.text);
                if (!mounted) return;
                setState(() => _sent = true);
              },
              child: const Text('KIRIM TAUTAN RESET'),
            ),
          ),
          if (_sent) ...[
            const SizedBox(height: 12),
            const Text(
              'Tautan reset kata sandi telah dikirim. Jika sudah membuka tautan pemulihan, masukkan kata sandi baru di bawah:',
              style: TextStyle(color: CyberColors.electricCyan, fontSize: 12),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _newPassCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Kata Sandi Baru'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () async {
                await ref
                    .read(authRepositoryProvider)
                    .completePasswordReset(_newPassCtrl.text);
                if (!context.mounted) return;
                Navigator.pop(context);
              },
              child: const Text('SIMPAN KATA SANDI BARU'),
            ),
          ],
        ],
      ),
    );
  }
}
