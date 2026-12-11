import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth/google_auth.dart';
import '../data/backend.dart';
import 'home_shell.dart';
import 'widgets.dart';

ThemeData _theme() => ThemeData(
      colorSchemeSeed: const Color(0xFF2E6B5E),
      useMaterial3: true,
    );

class HihuApp extends StatelessWidget {
  const HihuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hihu Lomba',
      theme: _theme(),
      home: const AuthGate(),
    );
  }
}

/// Ditampilkan jika config.json belum diisi saat build.
class ConfigMissingApp extends StatelessWidget {
  const ConfigMissingApp({super.key, required this.missing});

  final List<String> missing;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: _theme(),
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Konfigurasi belum diisi: ${missing.join(', ')}.\n\n'
              'Salin config.example.json menjadi config.json, isi nilainya, lalu jalankan:\n'
              'flutter run --dart-define-from-file=config.json',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final Stream<AuthState> _authChanges = supabase.auth.onAuthStateChange;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: _authChanges,
      builder: (context, _) {
        return supabase.auth.currentSession == null ? const LoginScreen() : const HomeShell();
      },
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _busy = false;

  Future<void> _login() async {
    setState(() => _busy = true);
    try {
      await signInWithGoogle();
    } catch (e) {
      if (mounted) showMessage(context, 'Login gagal: ${errorMessage(e)}');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Hihu Lomba', style: text.headlineMedium, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(
                'Tujuan, tugas, timeline, dan keputusan tim lomba di satu tempat.',
                style: text.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              FilledButton.icon(
                onPressed: _busy ? null : _login,
                icon: _busy
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.login),
                label: const Text('Masuk dengan Google'),
              ),
              const SizedBox(height: 12),
              Text(
                'Pakai Gmail pribadi. Akun Google kampus sering diblokir admin kampus.',
                style: text.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
