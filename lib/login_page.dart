import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';

import 'auth_database.dart';
import 'create_player_screen.dart';
import 'screens/game_loading_screen.dart';
import 'screens/lobby_screen.dart';
import 'screens/offline_mode_gate.dart';
import 'services/offline_progress_sync_service.dart';
import 'ui/pixel_wordmark.dart';

const String signUpRouteName = '/sign-up';

// ----------------------------- Palette -------------------------------------
class C {
  static const ink = Color(0xFF0D0620);
  static const deep = Color(0xFF1A0F3D);
  static const panel = Color(0xFF24145C);
  static const violet = Color(0xFF8F6BFF);
  static const violetDark = Color(0xFF5A38C4);
  static const violetLight = Color(0xFFCDBBFF);
  static const btnBg = Color(0xFF150B34);
  static const gold = Color(0xFFFFC933);
  static const goldLight = Color(0xFFFFF0A8);
  static const goldDark = Color(0xFFD98E04);
  static const pink = Color(0xFFFF5FB0);
  static const text = Color(0xFFD9CDFC);
  static const muted = Color(0xFFC9B3FF);
  static const hint = Color(0xFF8D7FC4);
}

TextStyle pixel(double size, Color color, {double spacing = 0}) =>
    GoogleFonts.pressStart2p(
      fontSize: size,
      color: color,
      letterSpacing: spacing,
      height: 1.2,
    );

TextStyle inter(
  double size,
  Color color, {
  FontWeight weight = FontWeight.w400,
  double spacing = 0,
}) => GoogleFonts.inter(
  fontSize: size,
  color: color,
  fontWeight: weight,
  letterSpacing: spacing,
);

// ----------------------------- Screen --------------------------------------
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    this.onOfflineMode,
    this.initialSignUp = false,
    this.onAccountCreated,
  });

  final VoidCallback? onOfflineMode;
  final bool initialSignUp;
  final VoidCallback? onAccountCreated;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _playerName = TextEditingController();
  bool _busy = false;
  late bool _isSignUp = widget.initialSignUp;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _playerName.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty ||
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  Future<void> _submit() async {
    if (_busy || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _busy = true);
    try {
      if (_isSignUp) {
        await AuthDatabase.instance.createAccount(
          email: _email.text.trim(),
          password: _password.text,
          playerName: _playerName.text.trim(),
        );
        widget.onAccountCreated?.call();
      } else {
        await AuthDatabase.instance.signIn(
          email: _email.text.trim(),
          password: _password.text,
        );
      }
    } on FirebaseAuthException catch (error) {
      _showMessage(authErrorMessage(error));
    } catch (error) {
      _showMessage(
        _isSignUp
            ? 'Unable to create your account: $error'
            : 'Unable to sign in: $error',
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _switchMode(bool isSignUp) {
    if (_busy || isSignUp == _isSignUp) return;
    _formKey.currentState?.reset();
    setState(() => _isSignUp = isSignUp);
  }

  Future<void> _signInWithGoogle() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await AuthDatabase.instance.signInWithGoogle();
    } on FirebaseAuthException catch (error) {
      _showMessage(authErrorMessage(error));
    } catch (error) {
      _showMessage('Unable to sign in with Google: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signInWithProvider(AuthProvider provider) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await AuthDatabase.instance.signInWithProvider(provider);
    } on FirebaseAuthException catch (error) {
      _showMessage(authErrorMessage(error));
    } catch (error) {
      _showMessage('Unable to sign in with this provider: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resetPassword() async {
    final validationError = _validateEmail(_email.text);
    if (validationError != null) {
      _showMessage('Enter a valid email address to reset your password.');
      return;
    }
    try {
      await AuthDatabase.instance.sendPasswordResetEmail(_email.text.trim());
      _showMessage('Password reset email sent.');
    } on FirebaseAuthException catch (error) {
      _showMessage(authErrorMessage(error));
    } catch (error) {
      _showMessage('Unable to send password reset email: $error');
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
      builder: (context, compact) => _LoginCard(
        formKey: _formKey,
        email: _email,
        password: _password,
        playerName: _playerName,
        busy: _busy,
        compact: compact,
        isSignUp: _isSignUp,
        onSubmit: _submit,
        onSwitchMode: _switchMode,
        onGoogle: _signInWithGoogle,
        onFacebook: () => _signInWithProvider(FacebookAuthProvider()),
        onForgotPassword: _resetPassword,
        onOfflineMode: widget.onOfflineMode,
      ),
    );
  }
}

String authErrorMessage(FirebaseAuthException error) {
  switch (error.code) {
    case 'email-already-in-use':
      return 'An account already exists for that email.';
    case 'invalid-email':
      return 'Enter a valid email address.';
    case 'invalid-credential':
    case 'user-not-found':
    case 'wrong-password':
      return 'The email or password is incorrect.';
    case 'weak-password':
      return 'Choose a stronger password.';
    case 'operation-not-allowed':
      return 'Google sign-in is disabled for this Firebase project. Enable Google under Firebase Authentication sign-in providers.';
    case 'unauthorized-domain':
      return 'This website is not authorized for Google sign-in. Add its domain in Firebase Authentication settings.';
    case 'app-not-authorized':
      return 'This app is not registered for Google sign-in. Check its Firebase app registration and OAuth setup.';
    case 'popup-blocked':
      return 'Allow pop-up windows for this website, then try Google sign-in again.';
    case 'web-storage-unsupported':
      return 'Google sign-in needs browser storage enabled. Enable cookies/storage and try again.';
    case 'unsupported-platform':
      return error.message ??
          'Google sign-in is not supported on this desktop platform.';
    case 'account-exists-with-different-credential':
      return 'An account already exists with a different sign-in method.';
    case 'network-request-failed':
      return 'Check your internet connection and try again.';
    case 'popup-closed-by-user':
      return 'The sign-in window was closed before completing sign-in.';
    default:
      return error.message ?? 'Authentication failed. Please try again.';
  }
}

class AuthPageFrame extends StatelessWidget {
  const AuthPageFrame({super.key, required this.builder});
  final Widget Function(BuildContext context, bool compact) builder;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: C.ink,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _Background(),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final landscape = constraints.maxWidth > constraints.maxHeight;
                final compact =
                    constraints.maxHeight < 500 || constraints.maxWidth < 480;

                Widget loginCard() => Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 556),
                    child: builder(context, compact),
                  ),
                );

                if (landscape) {
                  final brand = compact
                      ? const _LandscapeBrandPanel()
                      : const _BrandPanel(key: ValueKey('left-panel-artwork'));
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: compact ? 1 : 5,
                        child: Padding(
                          padding: EdgeInsets.all(compact ? 8 : 32),
                          child: brand,
                        ),
                      ),
                      Expanded(
                        flex: compact ? 1 : 6,
                        child: Padding(
                          padding: EdgeInsets.all(compact ? 8 : 32),
                          child: LayoutBuilder(
                            builder: (context, scrollConstraints) =>
                                SingleChildScrollView(
                                  keyboardDismissBehavior:
                                      ScrollViewKeyboardDismissBehavior.onDrag,
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                      minHeight: scrollConstraints.maxHeight,
                                    ),
                                    child: loginCard(),
                                  ),
                                ),
                          ),
                        ),
                      ),
                    ],
                  );
                }

                final pagePadding = constraints.maxWidth < 380 ? 8.0 : 12.0;
                final brandHeight = (constraints.maxHeight * .24)
                    .clamp(136.0, 210.0)
                    .toDouble();
                final scrollHeight = (constraints.maxHeight - pagePadding * 2)
                    .clamp(0.0, double.infinity)
                    .toDouble();
                return Padding(
                  padding: EdgeInsets.all(pagePadding),
                  child: SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: scrollHeight),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            height: brandHeight,
                            child: _BrandPanel(
                              compact: compact,
                              key: const ValueKey('left-panel-artwork'),
                            ),
                          ),
                          SizedBox(height: compact ? 8 : 20),
                          loginCard(),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ----------------------------- Background ----------------------------------
class _Background extends StatelessWidget {
  const _Background();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/images/login_bg.jpg',
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF0D0620), Color(0xFF2A1668)],
              ),
            ),
          ),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              stops: [0, 0.45, 1],
              colors: [
                Color(0xE00D0620), // .88
                Color(0xB81A0F3D), // .72
                Color(0x8C1A0F3D), // .55
              ],
            ),
          ),
        ),
        CustomPaint(painter: _GridPainter()),
      ],
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = C.violet.withValues(alpha: 0.14)
      ..strokeWidth = 1;
    for (double x = 0; x <= size.width; x += 48) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
    }
    for (double y = 0; y <= size.height; y += 48) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

// ----------------------------- Brand panel ---------------------------------
class _BrandPanel extends StatelessWidget {
  const _BrandPanel({super.key, this.compact = false});
  final bool compact;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final logoSize = (constraints.maxWidth * .075)
          .clamp(compact ? 14.0 : 22.0, compact ? 26.0 : 36.0)
          .toDouble();
      final gamepadHeight = (constraints.maxHeight * (compact ? .28 : .26))
          .clamp(45.0, compact ? 72.0 : 120.0)
          .toDouble();
      final taglineSize = (constraints.maxWidth * .055)
          .clamp(compact ? 9.0 : 12.0, compact ? 12.0 : 18.0)
          .toDouble();
      return Column(
        children: [
          Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PixelWordmark(size: logoSize),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: gamepadHeight * 154 / 91,
                      height: gamepadHeight,
                      child: const FittedBox(
                        fit: BoxFit.contain,
                        child: PixelGamepad(),
                      ),
                    ),
                    SizedBox(height: compact ? 8 : 14),
                    Text(
                      'CONNECT.',
                      textAlign: TextAlign.center,
                      style: pixel(taglineSize, C.text),
                    ),
                    Text(
                      'CODE.',
                      textAlign: TextAlign.center,
                      style: pixel(taglineSize, C.text),
                    ),
                    Text(
                      'LEVEL UP.',
                      textAlign: TextAlign.center,
                      style: pixel(taglineSize, C.gold),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text('© Codenect', style: inter(compact ? 9 : 11, C.muted)),
          ),
        ],
      );
    },
  );
}

class _LandscapeBrandPanel extends StatelessWidget {
  const _LandscapeBrandPanel();

  @override
  Widget build(BuildContext context) =>
      _BrandPanel(compact: true, key: const ValueKey('mobile-landscape-brand'));
}

/// Pixel-art gamepad icon.
class PixelGamepad extends StatelessWidget {
  const PixelGamepad({super.key});

  @override
  Widget build(BuildContext context) =>
      const CustomPaint(size: Size(154, 91), painter: _GamepadPainter());
}

class _GamepadPainter extends CustomPainter {
  const _GamepadPainter();

  void _r(Canvas c, double x, double y, double w, double h, Color col) =>
      c.drawRect(
        Rect.fromLTWH(x, y, w, h),
        Paint()
          ..isAntiAlias = false
          ..color = col,
      );

  @override
  void paint(Canvas c, Size s) {
    // Outline (inflated body + grips)
    const o = 5.0;
    void body(Color col, double inset) {
      _r(c, 7 + inset, 7 + inset, 140 - inset * 2, 56 - inset * 2, col);
      _r(c, 0 + inset, 42 + inset, 42 - inset * 2, 49 - inset * 2, col);
      _r(c, 112 + inset, 42 + inset, 42 - inset * 2, 49 - inset * 2, col);
    }

    // drop shadow
    c.save();
    c.translate(7, 7);
    body(C.ink.withValues(alpha: 0.6), -o);
    c.restore();
    body(C.ink, -o);
    body(C.violet, 0);
    // highlight / shade strips
    _r(c, 7, 7, 140, 7, C.violetLight);
    _r(c, 0, 49, 7, 35, C.violetLight);
    _r(c, 7, 56, 140, 7, C.violetDark);
    _r(c, 0, 84, 42, 7, C.violetDark);
    _r(c, 112, 84, 42, 7, C.violetDark);

    // D-pad
    _r(c, 28, 28, 7, 28, C.ink);
    _r(c, 21, 35, 21, 14, C.ink);
    _r(c, 20, 27, 9, 30, C.ink);
    _r(c, 10, 37, 29, 10, C.ink);
    _r(c, 22, 29, 5, 26, Colors.white);
    _r(c, 13, 39, 23, 5, Colors.white);

    // Buttons
    _r(c, 95, 25, 14, 14, C.gold);
    _r(c, 95, 25, 14, 7, C.goldLight);
    _r(c, 109, 46, 14, 14, C.pink);
    _r(c, 109, 46, 14, 7, const Color(0xFFFFD6EC));
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

// ----------------------------- Login card ----------------------------------
class _LoginCard extends StatelessWidget {
  const _LoginCard({
    required this.formKey,
    required this.email,
    required this.password,
    required this.playerName,
    required this.busy,
    required this.compact,
    required this.isSignUp,
    required this.onSubmit,
    required this.onSwitchMode,
    required this.onGoogle,
    required this.onFacebook,
    required this.onForgotPassword,
    required this.onOfflineMode,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController email;
  final TextEditingController password;
  final TextEditingController playerName;
  final bool busy;
  final bool compact;
  final bool isSignUp;
  final VoidCallback onSubmit;
  final ValueChanged<bool> onSwitchMode;
  final VoidCallback onGoogle;
  final VoidCallback onFacebook;
  final VoidCallback onForgotPassword;
  final VoidCallback? onOfflineMode;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // glow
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
          padding: EdgeInsets.all(compact ? 8 : 40),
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
              builder: (context, c) {
                final landscape =
                    MediaQuery.of(context).orientation == Orientation.landscape;
                final compactLandscape = compact && landscape;
                final twoSocialCols =
                    compactLandscape || c.maxWidth >= (compact ? 300 : 440);
                final twoFieldCols = compactLandscape
                    ? c.maxWidth >= 260
                    : c.maxWidth >=
                          (compact
                              ? (landscape ? 340 : 480)
                              : (landscape ? 440 : 540));
                final title = isSignUp ? 'NEW PLAYER' : 'PLAYER LOGIN';
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _modeTabs(),
                    SizedBox(height: compact ? 6 : 14),
                    if (!compact) ...[
                      _heading(title, compact),
                      const SizedBox(height: 10),
                      Text(
                        isSignUp
                            ? 'Create your player account to join the team.'
                            : 'Welcome back. Your team is waiting.',
                        style: inter(14, C.text),
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (isSignUp) ...[
                      PixelField(
                        key: const ValueKey('create-name'),
                        label: 'PLAYER NAME',
                        hint: 'Your player name',
                        controller: playerName,
                        compact: compact,
                        validator: (value) => (value?.trim().isEmpty ?? true)
                            ? 'Enter a player name.'
                            : null,
                      ),
                      SizedBox(height: compact ? 6 : 14),
                      PixelField(
                        key: const ValueKey('create-email'),
                        label: 'EMAIL',
                        hint: 'you@example.com',
                        controller: email,
                        keyboardType: TextInputType.emailAddress,
                        validator: _validateEmail,
                        compact: compact,
                      ),
                      SizedBox(height: compact ? 6 : 14),
                      PixelField(
                        key: const ValueKey('create-password'),
                        label: 'PASSWORD',
                        hint: 'Create a password',
                        controller: password,
                        obscure: true,
                        validator: _validatePassword,
                        compact: compact,
                      ),
                      SizedBox(height: compact ? 6 : 20),
                      PressStartButton(
                        onPressed: onSubmit,
                        label: 'CREATE ACCOUNT',
                        semanticLabel: 'Create account',
                        busy: busy,
                        compact: compact,
                      ),
                      SizedBox(height: compact ? 4 : 12),
                      _link(
                        label: 'Back to login',
                        color: C.gold,
                        onTap: busy ? null : () => onSwitchMode(false),
                        height: compact ? 32 : 40,
                        alignment: Alignment.center,
                      ),
                    ] else ...[
                      _responsiveRow(
                        twoSocialCols,
                        SocialButton(
                          label: 'Google',
                          icon: GoogleAuthIcon(size: compact ? 16 : 22),
                          onPressed: onGoogle,
                          enabled: !busy,
                          height: compact ? 38 : 52,
                        ),
                        SocialButton(
                          label: 'Facebook',
                          icon: FacebookAuthIcon(size: compact ? 16 : 22),
                          onPressed: onFacebook,
                          enabled: !busy,
                          height: compact ? 38 : 52,
                        ),
                      ),
                      SizedBox(height: compact ? 6 : 18),
                      _playerIdDivider(compact),
                      SizedBox(height: compact ? 6 : 18),
                      _responsiveRow(
                        twoFieldCols,
                        PixelField(
                          key: const ValueKey('login-email'),
                          label: 'EMAIL',
                          hint: 'you@example.com',
                          controller: email,
                          keyboardType: TextInputType.emailAddress,
                          validator: _validateEmail,
                          compact: compact,
                        ),
                        PixelField(
                          key: const ValueKey('login-password'),
                          label: 'PASSWORD',
                          hint: 'Enter password',
                          controller: password,
                          obscure: true,
                          validator: _validatePassword,
                          compact: compact,
                        ),
                      ),
                      SizedBox(height: compact ? 6 : 20),
                      PressStartButton(
                        onPressed: onSubmit,
                        label: 'PRESS START',
                        semanticLabel: 'Press start to sign in',
                        busy: busy,
                        compact: compact,
                      ),
                      SizedBox(height: compact ? 6 : 18),
                      if (compactLandscape)
                        _compactLoginActions()
                      else ...[
                        _OfflineModeButton(
                          onPressed: onOfflineMode,
                          compact: compact,
                        ),
                        SizedBox(height: compact ? 6 : 12),
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          runSpacing: compact ? 2 : 8,
                          spacing: compact ? 8 : 16,
                          children: [
                            _link(
                              label: 'Forgot password?',
                              color: C.muted,
                              onTap: busy ? null : onForgotPassword,
                              height: 40,
                            ),
                            _link(
                              label: 'New player? Create account',
                              color: C.gold,
                              onTap: busy ? null : () => onSwitchMode(true),
                              height: 40,
                            ),
                          ],
                        ),
                      ],
                    ],
                  ],
                );
              },
            ),
          ),
        ),
        // Corner studs
        const Positioned(left: -9, top: -9, child: _Stud()),
        const Positioned(right: -9, top: -9, child: _Stud()),
        const Positioned(left: -9, bottom: -9, child: _Stud()),
        const Positioned(right: -9, bottom: -9, child: _Stud()),
      ],
    );
  }

  Widget _modeTabs() {
    Widget tab(String label, bool active, VoidCallback onTap) => Expanded(
      child: Semantics(
        button: true,
        selected: active,
        label: label,
        child: InkWell(
          onTap: busy ? null : onTap,
          child: Container(
            height: compact ? 30 : 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: active ? C.violetDark : C.btnBg,
              border: Border.all(color: C.violet, width: 2),
            ),
            child: Text(
              label,
              style: pixel(compact ? 8 : 10, active ? C.gold : C.text),
            ),
          ),
        ),
      ),
    );

    return Row(
      children: [
        tab('LOGIN', !isSignUp, () => onSwitchMode(false)),
        SizedBox(width: compact ? 6 : 10),
        tab('SIGN UP', isSignUp, () => onSwitchMode(true)),
      ],
    );
  }

  Widget _heading(String title, bool compact) => Stack(
    children: [
      Transform.translate(
        offset: const Offset(2, 2),
        child: Text(title, style: pixel(compact ? 14 : 22, C.ink, spacing: 1)),
      ),
      Text(title, style: pixel(compact ? 14 : 22, C.gold, spacing: 1)),
    ],
  );

  Widget _playerIdDivider(bool compact) => Row(
    children: [
      Expanded(child: Container(height: 2, color: C.violetDark)),
      Padding(
        padding: EdgeInsets.symmetric(horizontal: compact ? 6 : 12),
        child: Text(
          'or use player ID',
          style: inter(compact ? 9 : 12, C.muted),
        ),
      ),
      Expanded(child: Container(height: 2, color: C.violetDark)),
    ],
  );

  Widget _compactLoginActions() => SizedBox(
    height: 40,
    child: Row(
      children: [
        Expanded(
          flex: 5,
          child: _OfflineModeButton(onPressed: onOfflineMode, compact: true),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 5,
          child: Column(
            children: [
              Expanded(
                child: _link(
                  label: 'Forgot password?',
                  color: C.muted,
                  onTap: busy ? null : onForgotPassword,
                  height: 20,
                ),
              ),
              Expanded(
                child: _link(
                  label: 'New player? Create account',
                  color: C.gold,
                  onTap: busy ? null : () => onSwitchMode(true),
                  height: 20,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _link({
    required String label,
    required Color color,
    required VoidCallback? onTap,
    required double height,
    Alignment alignment = Alignment.centerLeft,
  }) => InkWell(
    onTap: onTap,
    child: SizedBox(
      height: height,
      width: double.infinity,
      child: Align(
        alignment: alignment,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: alignment,
          child: Text(
            label,
            style: inter(compact ? 9 : 13, color, weight: FontWeight.w600),
          ),
        ),
      ),
    ),
  );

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

  Widget _responsiveRow(bool twoCols, Widget a, Widget b) {
    if (twoCols) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: a),
          SizedBox(width: compact ? 8 : 16),
          Expanded(child: b),
        ],
      );
    }
    return Column(
      children: [
        a,
        SizedBox(height: compact ? 8 : 14),
        b,
      ],
    );
  }
}

class _Stud extends StatelessWidget {
  const _Stud();

  @override
  Widget build(BuildContext context) => Container(
    width: 18,
    height: 18,
    color: C.ink,
    padding: const EdgeInsets.all(3),
    child: Container(color: C.gold),
  );
}

// ----------------------------- Components ----------------------------------
class SocialButton extends StatelessWidget {
  const SocialButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.enabled = true,
    this.height = 52,
  });
  final String label;
  final Widget icon;
  final VoidCallback onPressed;
  final bool enabled;
  final double height;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onPressed : null,
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: C.btnBg,
          border: Border.all(color: C.violetDark, width: 3),
          boxShadow: const [
            BoxShadow(color: C.ink, offset: Offset(0, 4), blurRadius: 0),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            icon,
            const SizedBox(width: 12),
            Text(
              label,
              style: inter(
                height <= 40 ? 11 : 15,
                Colors.white,
                weight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PixelField extends StatefulWidget {
  const PixelField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    this.obscure = false,
    this.keyboardType,
    this.validator,
    this.compact = false,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final bool obscure;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final bool compact;

  @override
  State<PixelField> createState() => _PixelFieldState();
}

class _PixelFieldState extends State<PixelField> {
  late bool _hidden = widget.obscure;
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: inter(
            widget.compact ? 10 : 12,
            C.gold,
            weight: FontWeight.w700,
            spacing: widget.compact ? 1 : 1.5,
          ),
        ),
        SizedBox(height: widget.compact ? 4 : 10),
        Container(
          constraints: BoxConstraints(minHeight: widget.compact ? 38 : 52),
          padding: EdgeInsets.symmetric(horizontal: widget.compact ? 8 : 14),
          decoration: BoxDecoration(
            color: C.ink,
            border: Border.all(
              color: _focus.hasFocus ? C.gold : C.violetDark,
              width: 3,
            ),
          ),
          alignment: Alignment.center,
          child: TextFormField(
            controller: widget.controller,
            focusNode: _focus,
            obscureText: _hidden,
            keyboardType: widget.keyboardType,
            validator: widget.validator,
            cursorColor: C.gold,
            style: inter(widget.compact ? 11 : 15, Colors.white),
            decoration: InputDecoration(
              isDense: true,
              border: InputBorder.none,
              hintText: widget.hint,
              hintStyle: inter(widget.compact ? 11 : 15, C.hint),
              suffixIcon: widget.obscure
                  ? GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(() => _hidden = !_hidden),
                      child: Tooltip(
                        message: _hidden ? 'Show password' : 'Hide password',
                        child: Icon(
                          _hidden ? Icons.visibility : Icons.visibility_off,
                          size: 18,
                          color: C.hint,
                        ),
                      ),
                    )
                  : null,
              suffixIconConstraints: const BoxConstraints(
                minWidth: 24,
                minHeight: 24,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _OfflineModeButton extends StatelessWidget {
  const _OfflineModeButton({required this.onPressed, required this.compact});

  final VoidCallback? onPressed;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: 'Play offline',
      child: InkWell(
        onTap: enabled ? onPressed : null,
        child: Container(
          width: double.infinity,
          height: compact ? 36 : 50,
          decoration: BoxDecoration(
            color: C.btnBg,
            border: Border.all(color: C.violet, width: 2),
            boxShadow: const [BoxShadow(color: C.ink, offset: Offset(4, 4))],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.wifi_off,
                size: compact ? 14 : 20,
                color: enabled ? C.violetLight : C.hint,
              ),
              SizedBox(width: compact ? 4 : 10),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'PLAY OFFLINE',
                    style: pixel(
                      compact ? 8 : 12,
                      enabled ? C.violetLight : C.hint,
                      spacing: compact ? 0 : 1,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PressStartButton extends StatefulWidget {
  const PressStartButton({
    super.key,
    required this.onPressed,
    this.label = 'PRESS START',
    this.semanticLabel = 'Press start to sign in',
    this.busy = false,
    this.compact = false,
  });
  final VoidCallback onPressed;
  final String label;
  final String semanticLabel;
  final bool busy;
  final bool compact;

  @override
  State<PressStartButton> createState() => _PressStartButtonState();
}

class _PressStartButtonState extends State<PressStartButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    const depth = 4.0;
    final height = widget.compact ? 38.0 : 72.0;
    final fontSize = widget.compact ? 10.0 : 18.0;
    return Semantics(
      button: true,
      enabled: !widget.busy,
      label: widget.semanticLabel,
      child: GestureDetector(
        onTapDown: widget.busy ? null : (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: widget.busy
            ? null
            : (_) {
                setState(() => _down = false);
                widget.onPressed();
              },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 60),
          width: double.infinity,
          height: height,
          margin: EdgeInsets.only(
            top: _down ? depth : 0,
            bottom: _down ? 0 : depth,
          ),
          decoration: BoxDecoration(
            color: C.gold,
            border: Border.all(color: C.ink, width: 4),
            boxShadow: _down
                ? []
                : const [
                    BoxShadow(
                      color: C.ink,
                      offset: Offset(0, depth),
                      blurRadius: 0,
                    ),
                  ],
          ),
          child: Stack(
            children: [
              // top highlight
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: 5,
                child: Container(color: C.goldLight),
              ),
              // bottom shade
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 7,
                child: Container(color: C.goldDark),
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: widget.busy
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            color: Color(0xFF2A1608),
                          ),
                        )
                      : Text(
                          widget.label,
                          style: pixel(
                            fontSize,
                            const Color(0xFF2A1608),
                            spacing: widget.compact ? 1 : 2,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ----------------------------- Brand icons ---------------------------------
class GoogleAuthIcon extends StatelessWidget {
  const GoogleAuthIcon({super.key, this.size = 22});
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _GoogleGPainter());
}

class _GoogleGPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final stroke = s.width * 0.22;
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      s.width - stroke,
      s.height - stroke,
    );
    Paint p(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    const pi = 3.1415926;
    canvas.drawArc(
      rect,
      -0.35 * pi,
      -0.65 * pi,
      false,
      p(const Color(0xFFEA4335)),
    );
    canvas.drawArc(
      rect,
      -pi * 1.0,
      -0.55 * pi,
      false,
      p(const Color(0xFFFBBC05)),
    );
    canvas.drawArc(
      rect,
      pi * 0.55,
      0.45 * pi,
      false,
      p(const Color(0xFF34A853)),
    );
    canvas.drawArc(
      rect,
      pi * 0.1,
      0.45 * pi,
      false,
      p(const Color(0xFF4285F4)),
    );
    canvas.drawRect(
      Rect.fromLTWH(
        s.width * 0.5,
        s.height * 0.42,
        s.width * 0.47,
        stroke * 0.9,
      ),
      Paint()..color = const Color(0xFF4285F4),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class FacebookAuthIcon extends StatelessWidget {
  const FacebookAuthIcon({super.key, this.size = 22});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: const BoxDecoration(
      color: Color(0xFF1877F2),
      shape: BoxShape.circle,
    ),
    alignment: Alignment.bottomCenter,
    child: Text(
      'f',
      style: GoogleFonts.inter(
        fontSize: size * 0.85,
        fontWeight: FontWeight.w800,
        color: Colors.white,
        height: 1.15,
      ),
    ),
  );
}

class LoginPage extends LoginScreen {
  const LoginPage({super.key, super.onOfflineMode});
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _offlineMode = false;
  String? _offlineUserId;

  void _enterOfflineMode({String? userId}) {
    setState(() {
      _offlineMode = true;
      _offlineUserId = userId;
    });
  }

  void _returnOnline() {
    setState(() {
      _offlineMode = false;
      _offlineUserId = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_offlineMode) {
      return OfflineModeGate(
        accountUserId: _offlineUserId,
        onConnectAccount: _returnOnline,
      );
    }

    return StreamBuilder<User?>(
      stream: AuthDatabase.instance.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            backgroundColor: C.ink,
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Unable to check your sign-in status: ${snapshot.error}',
                      style: inter(16, Colors.white),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.tonal(
                      onPressed: _enterOfflineMode,
                      child: const Text('Play offline'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        if (!snapshot.hasData) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const GameLoadingScreen(message: 'CHECKING PLAYER');
          }
          return LoginPage(onOfflineMode: _enterOfflineMode);
        }
        return _PlayerGate(
          key: ValueKey(snapshot.data!.uid),
          user: snapshot.data!,
          onOfflineMode: () => _enterOfflineMode(userId: snapshot.data!.uid),
        );
      },
    );
  }
}

/// Decides what a signed-in user sees:
///  - no saved character  -> CreatePlayerScreen, then the lobby
///  - saved character     -> lobby directly
class _PlayerGate extends StatefulWidget {
  const _PlayerGate({
    super.key,
    required this.user,
    required this.onOfflineMode,
  });

  final User user;
  final VoidCallback onOfflineMode;

  @override
  State<_PlayerGate> createState() => _PlayerGateState();
}

class _PlayerGateState extends State<_PlayerGate> {
  late Future<PlayerConfig?> _load = _loadPlayer();
  PlayerConfig? _justCreated;

  DocumentReference<Map<String, dynamic>> get _doc =>
      FirebaseFirestore.instance.collection('users').doc(widget.user.uid);

  Future<PlayerConfig?> _loadPlayer() async {
    await OfflineProgressSyncService.instance.syncToAccount(widget.user.uid);
    final snap = await _doc.get();
    final p = snap.data()?['player'];
    if (p is! Map) return null;
    int n(String k) => (p[k] as num?)?.toInt() ?? 0;
    final name = (p['name'] as String?) ?? '';
    if (name.isEmpty) return null;
    return PlayerConfig(
      name,
      n('gender'),
      n('skin'),
      n('hairLength'),
      n('hairColor'),
      n('outfit'),
    );
  }

  Future<void> _savePlayer(PlayerConfig player) async {
    try {
      await _doc.set({'player': player.toJson()}, SetOptions(merge: true));
      if (!mounted) return;
      setState(() => _justCreated = player);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to save your character: $error')),
      );
    }
  }

  Future<void> _signOut() async {
    try {
      await AuthDatabase.instance.signOut();
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message ?? 'Unable to sign out.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final created = _justCreated;
    if (created != null) {
      return LobbyScreen(
        player: created,
        onSignOut: _signOut,
        userId: widget.user.uid,
        progressStore: SyncedGameProgressStore(userId: widget.user.uid),
      );
    }
    return FutureBuilder<PlayerConfig?>(
      future: _load,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Scaffold(
            backgroundColor: C.ink,
            body: Center(child: CircularProgressIndicator(color: C.gold)),
          );
        }
        if (snap.hasError) {
          return Scaffold(
            backgroundColor: C.ink,
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Unable to load your player: ${snap.error}',
                      style: inter(14, Colors.white),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => setState(() => _load = _loadPlayer()),
                      child: const Text('Try again'),
                    ),
                    FilledButton.tonal(
                      onPressed: widget.onOfflineMode,
                      child: const Text('Play offline'),
                    ),
                    TextButton(
                      onPressed: _signOut,
                      child: const Text('Sign out'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        final saved = snap.data;
        if (saved != null) {
          return LobbyScreen(
            player: saved,
            onSignOut: _signOut,
            userId: widget.user.uid,
            progressStore: SyncedGameProgressStore(userId: widget.user.uid),
          );
        }
        return CreatePlayerScreen(onBack: _signOut, onStart: _savePlayer);
      },
    );
  }
}
