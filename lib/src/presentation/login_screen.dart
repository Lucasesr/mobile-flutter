import 'package:flutter/material.dart';

import '../app/app_controller.dart';
import '../app/theme.dart';
import 'widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.app});

  final AppController app;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController(text: 'manager@example.com');
  final _password = TextEditingController(text: 'demo-password');
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l = context.l10n;
    setState(() {
      _busy = true;
      _error = null;
    });
    final code = await widget.app.login(_email.text.trim(), _password.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = switch (code) {
        null => null,
        'manager_only' => l.loginManagerOnly,
        'offline' => l.offlineHint,
        'rate_limited' => l.loginRateLimited,
        _ => l.loginInvalid,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final expired = widget.app.sessionExpired;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          children: [
            const DemoBanner(),
            const SizedBox(height: 40),
            Text(
              l.appTitle.toUpperCase(),
              style: TextStyle(color: c.accent, letterSpacing: 2.4, fontWeight: FontWeight.w700, fontSize: 12),
            ),
            const SizedBox(height: 10),
            Text(l.loginTitle, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(l.loginSubtitle, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 28),
            if (expired) ...[
              Pill(label: l.sessionExpired, color: c.warning, icon: Icons.lock_clock_outlined),
              const SizedBox(height: 16),
            ],
            TextField(
              key: const ValueKey('login-email'),
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              decoration: InputDecoration(labelText: l.emailLabel),
            ),
            const SizedBox(height: 14),
            TextField(
              key: const ValueKey('login-password'),
              controller: _password,
              obscureText: true,
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(labelText: l.passwordLabel),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: TextStyle(color: c.danger)),
            ],
            const SizedBox(height: 22),
            SizedBox(
              height: 52,
              child: FilledButton(
                key: const ValueKey('login-submit'),
                onPressed: _busy ? null : _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: c.accent,
                  foregroundColor: c.onAccent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: _busy
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: c.onAccent),
                      )
                    : Text(l.loginButton),
              ),
            ),
            const SizedBox(height: 18),
            Text(l.loginDemoHint, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
