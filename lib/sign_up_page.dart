import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'auth_database.dart';
import 'login_page.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  static const routeName = signUpRouteName;

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  final _playerName = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _playerName.dispose();
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _busy = true);
    try {
      await AuthDatabase.instance.createAccount(
        email: _email.text.trim(),
        password: _password.text,
        playerName: _playerName.text.trim(),
      );
      if (mounted) Navigator.of(context).pop();
    } on FirebaseAuthException catch (error) {
      _showMessage(authErrorMessage(error));
    } catch (error) {
      _showMessage('Unable to create your account: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signInWithProvider(AuthProvider provider) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await AuthDatabase.instance.signInWithProvider(provider);
      if (mounted) Navigator.of(context).pop();
    } on FirebaseAuthException catch (error) {
      _showMessage(authErrorMessage(error));
    } catch (error) {
      _showMessage('Unable to sign in with this provider: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signInWithGoogle() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await AuthDatabase.instance.signInWithGoogle();
      if (mounted) Navigator.of(context).pop();
    } on FirebaseAuthException catch (error) {
      _showMessage(authErrorMessage(error));
    } catch (error) {
      _showMessage('Unable to sign in with Google: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return AuthPageFrame(
      builder: (context, compact) => _SignUpCard(
        formKey: _formKey,
        playerName: _playerName,
        email: _email,
        password: _password,
        confirmPassword: _confirmPassword,
        busy: _busy,
        compact: compact,
        onSubmit: _submit,
        onGoogle: _signInWithGoogle,
        onFacebook: () => _signInWithProvider(FacebookAuthProvider()),
        onBackToLogin: () => Navigator.of(context).pop(),
      ),
    );
  }
}

class _SignUpCard extends StatelessWidget {
  const _SignUpCard({
    required this.formKey,
    required this.playerName,
    required this.email,
    required this.password,
    required this.confirmPassword,
    required this.busy,
    required this.compact,
    required this.onSubmit,
    required this.onGoogle,
    required this.onFacebook,
    required this.onBackToLogin,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController playerName;
  final TextEditingController email;
  final TextEditingController password;
  final TextEditingController confirmPassword;
  final bool busy;
  final bool compact;
  final VoidCallback onSubmit;
  final VoidCallback onGoogle;
  final VoidCallback onFacebook;
  final VoidCallback onBackToLogin;

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty ||
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if ((value ?? '').length < 6) return 'Use at least 6 characters.';
    return null;
  }

  Widget _responsiveRow(bool twoColumns, Widget first, Widget second) {
    if (twoColumns) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: first),
          SizedBox(width: compact ? 8 : 16),
          Expanded(child: second),
        ],
      );
    }
    return Column(
      children: [
        first,
        SizedBox(height: compact ? 8 : 14),
        second,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: C.violet.withValues(alpha: 0.35),
                  blurRadius: 40,
                  spreadRadius: 2,
                ),
              ],
            ),
          ),
        ),
        Container(
          padding: EdgeInsets.all(compact ? 14 : 40),
          decoration: BoxDecoration(
            color: C.panel.withValues(alpha: 0.94),
            border: Border.all(color: C.violet, width: 4),
            boxShadow: const [
              BoxShadow(color: C.ink, offset: Offset(10, 10), blurRadius: 0),
            ],
          ),
          child: Form(
            key: formKey,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final twoColumns =
                    constraints.maxWidth >= (compact ? 400 : 440);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Stack(
                      children: [
                        Transform.translate(
                          offset: const Offset(3, 3),
                          child: Text(
                            'NEW PLAYER',
                            style: pixel(compact ? 16 : 24, C.ink, spacing: 1),
                          ),
                        ),
                        Text(
                          'NEW PLAYER',
                          style: pixel(compact ? 16 : 24, C.gold, spacing: 1),
                        ),
                      ],
                    ),
                    SizedBox(height: compact ? 6 : 18),
                    Text(
                      'Create your player account to join the team.',
                      style: inter(compact ? 12 : 15, C.text),
                    ),
                    SizedBox(height: compact ? 10 : 26),
                    _responsiveRow(
                      twoColumns,
                      SocialButton(
                        label: 'Google',
                        icon: GoogleAuthIcon(size: compact ? 18 : 22),
                        onPressed: onGoogle,
                        enabled: !busy,
                        height: compact ? 40 : 52,
                      ),
                      SocialButton(
                        label: 'Facebook',
                        icon: FacebookAuthIcon(size: compact ? 18 : 22),
                        onPressed: onFacebook,
                        enabled: !busy,
                        height: compact ? 40 : 52,
                      ),
                    ),
                    SizedBox(height: compact ? 10 : 24),
                    Row(
                      children: [
                        Expanded(
                          child: Container(height: 3, color: C.violetDark),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: compact ? 8 : 14,
                          ),
                          child: Text(
                            'or use player ID',
                            style: inter(compact ? 10 : 13, C.muted),
                          ),
                        ),
                        Expanded(
                          child: Container(height: 3, color: C.violetDark),
                        ),
                      ],
                    ),
                    SizedBox(height: compact ? 10 : 24),
                    _responsiveRow(
                      twoColumns,
                      PixelField(
                        label: 'PLAYER NAME',
                        hint: 'Your player name',
                        controller: playerName,
                        compact: compact,
                        validator: (value) => (value?.trim().isEmpty ?? true)
                            ? 'Enter a player name.'
                            : null,
                      ),
                      PixelField(
                        key: const ValueKey('create-email'),
                        label: 'EMAIL',
                        hint: 'you@example.com',
                        controller: email,
                        keyboardType: TextInputType.emailAddress,
                        validator: _validateEmail,
                        compact: compact,
                      ),
                    ),
                    SizedBox(height: compact ? 8 : 14),
                    _responsiveRow(
                      twoColumns,
                      PixelField(
                        key: const ValueKey('create-password'),
                        label: 'PASSWORD',
                        hint: 'Create a password',
                        controller: password,
                        obscure: true,
                        validator: _validatePassword,
                        compact: compact,
                      ),
                      PixelField(
                        key: const ValueKey('create-confirm-password'),
                        label: 'CONFIRM PASSWORD',
                        hint: 'Enter password again',
                        controller: confirmPassword,
                        obscure: true,
                        compact: compact,
                        validator: (value) {
                          if (value?.isEmpty ?? true) {
                            return 'Confirm your password.';
                          }
                          return value != password.text
                              ? 'Passwords do not match.'
                              : null;
                        },
                      ),
                    ),
                    SizedBox(height: compact ? 8 : 30),
                    PressStartButton(
                      onPressed: onSubmit,
                      label: 'CREATE ACCOUNT',
                      semanticLabel: 'Create account',
                      busy: busy,
                      compact: compact,
                    ),
                    SizedBox(height: compact ? 8 : 26),
                    Align(
                      alignment: Alignment.centerRight,
                      child: InkWell(
                        onTap: busy ? null : onBackToLogin,
                        child: Text(
                          'Already a player? Sign in',
                          style: inter(
                            compact ? 11 : 14,
                            C.gold,
                            weight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
