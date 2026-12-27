import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import 'auth_controller.dart';

const _logo = 'assets/images/owepay_logo.png';
const _logoWhite = 'assets/images/owepay_logo_white.png';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _isSignUp = true;
  bool _hidePassword = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final controller = ref.read(authControllerProvider.notifier);
    final email = _email.text.trim();
    if (_isSignUp) {
      controller.signUp(email, _password.text);
    } else {
      controller.signIn(email, _password.text);
    }
  }

  void _setMode(bool isSignUp) {
    // reset() clears validation errors but also the email, so keep a copy.
    final email = _email.text;
    _formKey.currentState?.reset();
    _password.clear();
    _confirm.clear();
    setState(() => _isSignUp = isSignUp);
    _email.text = email;
  }

  String _message(Object error) {
    if (error is! FirebaseAuthException) {
      return 'Sign-in failed. Please try again.';
    }
    return switch (error.code) {
      'email-already-in-use' => 'That email already has an account.',
      'invalid-email' => 'Enter a valid email address.',
      'weak-password' => 'Choose a stronger password.',
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' => 'Wrong email or password.',
      'network-request-failed' => 'Check your internet connection.',
      _ => error.message ?? 'Authentication failed.',
    };
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authControllerProvider, (_, next) {
      if (next.hasError && !next.isLoading) {
        debugPrint('Auth error: ${next.error}');
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(_message(next.error!))));
      }
    });
    final busy = ref.watch(authControllerProvider).isLoading;

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 900;
          final form = Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: _buildForm(context, busy: busy, showLogo: !wide),
              ),
            ),
          );

          if (!wide) return SafeArea(child: form);

          return Row(
            children: [
              const Expanded(child: _BrandPanel()),
              Expanded(child: form),
            ],
          );
        },
      ),
    );
  }

  Widget _buildForm(
    BuildContext context, {
    required bool busy,
    required bool showLogo,
  }) {
    final text = Theme.of(context).textTheme;

    return Form(
      key: _formKey,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (showLogo) ...[
              Center(
                child: Image.asset(_logo, width: 220, semanticLabel: 'OWEpay'),
              ),
              const SizedBox(height: 32),
            ],
            Text(
              _isSignUp ? 'Create your account' : 'Welcome back',
              style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              _isSignUp
                  ? 'Sign up to get started with OWEpay.'
                  : 'Sign in to continue to OWEpay.',
              style: text.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, label: Text('Sign up')),
                ButtonSegment(value: false, label: Text('Sign in')),
              ],
              selected: {_isSignUp},
              showSelectedIcon: false,
              onSelectionChanged: busy
                  ? null
                  : (selection) => _setMode(selection.first),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.mail_outline),
              ),
              validator: (v) =>
                  (v ?? '').contains('@') ? null : 'Enter a valid email',
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _password,
              obscureText: _hidePassword,
              textInputAction: _isSignUp
                  ? TextInputAction.next
                  : TextInputAction.done,
              autofillHints: [
                _isSignUp ? AutofillHints.newPassword : AutofillHints.password,
              ],
              decoration: InputDecoration(
                labelText: 'Password',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  tooltip: _hidePassword ? 'Show password' : 'Hide password',
                  icon: Icon(
                    _hidePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                  onPressed: () =>
                      setState(() => _hidePassword = !_hidePassword),
                ),
              ),
              validator: (v) =>
                  (v ?? '').length >= 6 ? null : 'At least 6 characters',
              onFieldSubmitted: (_) {
                if (!_isSignUp && !busy) _submit();
              },
            ),
            if (_isSignUp) ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: _confirm,
                obscureText: _hidePassword,
                decoration: const InputDecoration(
                  labelText: 'Confirm password',
                  prefixIcon: Icon(Icons.lock_outline),
                ),
                validator: (v) =>
                    v == _password.text ? null : 'Passwords do not match',
                onFieldSubmitted: (_) {
                  if (!busy) _submit();
                },
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: busy ? null : _submit,
              child: busy
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(_isSignUp ? 'Create account' : 'Sign in'),
            ),
            const SizedBox(height: 16),
            const Row(
              children: [
                Expanded(child: Divider()),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text('or'),
                ),
                Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: busy
                  ? null
                  : ref.read(authControllerProvider.notifier).signInWithGoogle,
              icon: const Icon(Icons.login),
              label: const Text('Continue with Google'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shown beside the form on wide screens.
class _BrandPanel extends StatelessWidget {
  const _BrandPanel();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.navy,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(48),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Image.asset(_logoWhite, semanticLabel: 'OWEpay'),
      ),
    );
  }
}
