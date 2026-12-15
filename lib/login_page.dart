import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';

import 'auth_database.dart';
import 'create_player_screen.dart';
import 'screens/lobby_screen.dart';
import 'screens/offline_mode_gate.dart';
import 'models/student_models.dart';
import 'screens/account_pages.dart';
import 'screens/admin_website_notice.dart';
import 'services/account_service.dart';
import 'services/cloud_save_sync_service.dart';
import 'services/game_state.dart';
import 'services/offline_game_progress_store.dart';
import 'services/offline_progress_sync_service.dart';
import 'services/player_stats_service.dart';
import 'services/progress_cloud_service.dart';
import 'services/social_account_guard.dart';
import 'ui/animated_codenect_background.dart';
import 'ui/pixel_wordmark.dart';
import 'services/connection_status.dart';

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
    this.initialPasswordResetCode,
    this.initialResetExpired = false,
  });

  final VoidCallback? onOfflineMode;
  final bool initialSignUp;
  final VoidCallback? onAccountCreated;
  final String? initialPasswordResetCode;
  final bool initialResetExpired;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  bool _busy = false;
  late bool _isSignUp = widget.initialSignUp;
  bool _isRecoveringPassword = false;
  bool _recoveryEmailSent = false;
  bool _recoveryEmailResent = false;
  bool _passwordUpdated = false;
  bool _passwordVisible = false;
  bool _confirmPasswordVisible = false;
  bool _resetCodeExpired = false;
  String? _passwordResetCode;

  @override
  void initState() {
    super.initState();
    _resetCodeExpired = widget.initialResetExpired;
    _passwordResetCode = widget.initialPasswordResetCode;
    final resetCode = _passwordResetCode;
    _isRecoveringPassword = widget.initialResetExpired || resetCode != null;
    if (resetCode != null && resetCode.isNotEmpty) {
      _verifyPasswordResetCode(resetCode);
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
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
    if (_busy) return;
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    if (_isRecoveringPassword) {
      if (_passwordResetCode == null) {
        await _sendPasswordResetEmail();
      } else {
        await _saveNewPassword();
      }
      return;
    }
    setState(() => _busy = true);
    try {
      if (_isSignUp) {
        await AuthDatabase.instance.createAccount(
          email: _email.text.trim(),
          password: _password.text,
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
        friendlyError(
          error,
          action: _isSignUp ? 'create your account' : 'sign in',
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _switchMode(bool isSignUp) {
    if (_busy || isSignUp == _isSignUp) return;
    _formKey.currentState?.reset();
    setState(() {
      _isSignUp = isSignUp;
      _isRecoveringPassword = false;
    });
  }

  void _openPasswordRecovery() {
    if (_busy) return;
    setState(() {
      _isRecoveringPassword = true;
      _recoveryEmailSent = false;
      _recoveryEmailResent = false;
    });
  }

  void _returnToLogin() {
    setState(() {
      _isRecoveringPassword = false;
      _passwordUpdated = false;
      _recoveryEmailSent = false;
      _recoveryEmailResent = false;
      _resetCodeExpired = false;
      _password.clear();
      _confirmPassword.clear();
    });
  }

  Future<void> _sendPasswordResetEmail() async {
    final validationError = _validateEmail(_email.text);
    if (validationError != null) {
      return;
    }
    setState(() => _busy = true);
    try {
      await AuthDatabase.instance.sendPasswordResetEmail(_email.text.trim());
      if (mounted) {
        setState(() {
          _recoveryEmailSent = true;
        });
      }
    } on FirebaseAuthException catch (error) {
      _showMessage(authErrorMessage(error));
    } catch (error) {
      _showMessage(friendlyError(error, action: 'send the password email'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resendPasswordResetEmail() async {
    final canResend = _email.text.trim().isNotEmpty;
    setState(() {
      _passwordResetCode = null;
      _resetCodeExpired = false;
      _recoveryEmailResent = canResend;
      _recoveryEmailSent = canResend;
    });
    if (canResend) await _sendPasswordResetEmail();
  }

  Future<void> _verifyPasswordResetCode(String code) async {
    setState(() => _busy = true);
    try {
      final email = await AuthDatabase.instance.verifyPasswordResetCode(code);
      if (mounted) {
        setState(() {
          _email.text = email;
          _resetCodeExpired = false;
        });
      }
    } on FirebaseAuthException {
      if (mounted) setState(() => _resetCodeExpired = true);
    } catch (error) {
      if (mounted) {
        setState(() => _resetCodeExpired = true);
        _showMessage(
          friendlyError(error, action: 'check the password reset link'),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _saveNewPassword() async {
    final code = _passwordResetCode;
    if (code == null) {
      setState(() => _resetCodeExpired = true);
      return;
    }
    setState(() => _busy = true);
    try {
      await AuthDatabase.instance.confirmPasswordReset(
        code: code,
        newPassword: _password.text,
      );
      if (mounted) setState(() => _passwordUpdated = true);
    } on FirebaseAuthException catch (error) {
      final codeExpired =
          error.code == 'expired-action-code' ||
          error.code == 'invalid-action-code';
      if (mounted) {
        setState(() {
          _resetCodeExpired = codeExpired;
        });
      }
      _showMessage(authErrorMessage(error));
    } catch (error) {
      _showMessage(friendlyError(error, action: 'update your password'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signInWithGoogle() => _signInWithSocialProvider(
    () => AuthDatabase.instance.signInWithGoogle(signingUp: _isSignUp),
    'Google',
  );

  Future<void> _signInWithFacebook() => _signInWithSocialProvider(
    () => AuthDatabase.instance.signInWithFacebook(signingUp: _isSignUp),
    'Facebook',
  );

  Future<void> _signInWithSocialProvider(
    Future<UserCredential> Function() signIn,
    String providerName,
  ) async {
    if (_busy) return;
    setState(() => _busy = true);
    var needsAccount = false;
    try {
      await signIn();
      if (_isSignUp) widget.onAccountCreated?.call();
    } on NoCodenectAccount {
      needsAccount = true;
    } catch (error) {
      _showMessage(socialAuthErrorMessage(error, providerName: providerName));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (!needsAccount || !mounted) return;
    _switchMode(true);
    _showMessage(
      noAccountMessage(providerName),
      duration: const Duration(seconds: 6),
    );
  }

  void _showMessage(
    String message, {
    Duration duration = const Duration(seconds: 3),
  }) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), duration: duration));
  }

  @override
  Widget build(BuildContext context) {
    return AuthPageFrame(
      builder: (context, compact) => _NativeAuthPanel(
        formKey: _formKey,
        email: _email,
        password: _password,
        confirmPassword: _confirmPassword,
        busy: _busy,
        compact: compact,
        narrow: MediaQuery.sizeOf(context).width < 760,
        isSignUp: _isSignUp,
        isRecoveringPassword: _isRecoveringPassword,
        hasPasswordResetCode: _passwordResetCode != null,
        recoveryEmailSent: _recoveryEmailSent,
        recoveryEmailResent: _recoveryEmailResent,
        passwordUpdated: _passwordUpdated,
        resetCodeExpired: _resetCodeExpired,
        passwordVisible: _passwordVisible,
        confirmPasswordVisible: _confirmPasswordVisible,
        onSubmit: _submit,
        onSwitchMode: _switchMode,
        onGoogle: _signInWithGoogle,
        onFacebook: _signInWithFacebook,
        onOpenRecovery: _openPasswordRecovery,
        onReturnToLogin: _returnToLogin,
        onResendReset: _resendPasswordResetEmail,
        onOfflineMode: widget.onOfflineMode,
        onTogglePassword: () =>
            setState(() => _passwordVisible = !_passwordVisible),
        onToggleConfirmPassword: () =>
            setState(() => _confirmPasswordVisible = !_confirmPasswordVisible),
      ),
    );
  }
}

/// Shown when Google / Facebook is used to sign in before creating an account.
String noAccountMessage(String providerName) =>
    'This $providerName account has no Codenect account yet. Create one here '
    'first, then you can sign in with $providerName.';

String authErrorMessage(FirebaseAuthException error) {
  final message = error.message?.toLowerCase() ?? '';
  if (message.contains('package certificate hash') ||
      message.contains('certificate hash')) {
    return 'Google sign-in needs this Android app\'s SHA-1 certificate in Firebase Project settings. Add the debug and release fingerprints, enable Google sign-in, download the updated google-services.json, and rebuild.';
  }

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
      return 'This sign-in provider is disabled in Firebase Authentication. Enable it under Sign-in method and add its provider credentials.';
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
    case 'invalid-cert-hash':
      return 'This copy of the game is not registered for Google and Facebook sign-in yet. Use your email instead.';
    case 'popup-closed-by-user':
    case 'web-context-canceled':
    case 'web-context-cancelled':
    case 'canceled':
      return 'The sign-in window was closed before completing sign-in.';
    case 'facebook-not-set-up':
      return 'Facebook sign-in is not ready in this copy of the game. Use Google or your email instead.';
    case 'facebook-login-open':
      return 'The Facebook login is already open.';
    case 'facebook-login-failed':
      debugPrint('Facebook login failed: ${error.message}');
      return 'Facebook could not sign you in. Try again, or use Google or your email. (${error.code})';
    default:
      // Firebase's own wording can be technical; keep it in the debug log.
      debugPrint('Sign-in failed (${error.code}): ${error.message}');
      // The code is shown so a setup problem can be told from a bad connection.
      return 'Could not sign in. Please try again. (${error.code})';
  }
}

String socialAuthErrorMessage(Object error, {required String providerName}) {
  final message = error is FirebaseAuthException
      ? error.message ?? error.code
      : error.toString();
  if (providerName == 'Google' &&
      message.toLowerCase().contains('certificate hash')) {
    return authErrorMessage(
      FirebaseAuthException(code: 'internal-error', message: message),
    );
  }
  // No password was typed here, so this is not a wrong email or password.
  if (error is FirebaseAuthException && error.code == 'invalid-credential') {
    debugPrint('$providerName login refused: ${error.message}');
    return '$providerName sign-in was refused. Try again, or use your email. (${error.code})';
  }
  if (error is FirebaseAuthException) return authErrorMessage(error);
  return friendlyError(error, action: 'sign in with $providerName');
}

class AuthPageFrame extends StatelessWidget {
  const AuthPageFrame({super.key, required this.builder});
  final Widget Function(BuildContext context, bool compact) builder;

  @override
  Widget build(BuildContext context) {
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: C.ink,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _Background(),
          LayoutBuilder(
            builder: (context, constraints) {
              final compact =
                  constraints.maxWidth < 760 || constraints.maxHeight < 420;
              if (keyboardOpen) {
                return SafeArea(
                  minimum: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: builder(context, true),
                    ),
                  ),
                );
              }
              if (constraints.maxWidth >= constraints.maxHeight) {
                return SafeArea(
                  minimum: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 54,
                        child: _AuthBrandPanel(compact: compact),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        flex: 46,
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 520),
                            child: builder(context, compact),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }
              return SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: Column(
                        children: [
                          SizedBox(
                            height: 210,
                            child: _AuthBrandPanel(compact: true),
                          ),
                          const SizedBox(height: 12),
                          builder(context, true),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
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
        const AnimatedCodenectBackground(),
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

class _AuthBrandPanel extends StatelessWidget {
  const _AuthBrandPanel({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final logoSize = (constraints.maxWidth * 0.39)
          .clamp(compact ? 24.0 : 32.0, compact ? 40.0 : 56.0)
          .toDouble();
      final gamepadHeight = (constraints.maxHeight * 0.22)
          .clamp(compact ? 42.0 : 58.0, compact ? 68.0 : 90.0)
          .toDouble();
      final taglineSize = (constraints.maxWidth * 0.034)
          .clamp(compact ? 10.0 : 13.0, compact ? 14.0 : 18.0)
          .toDouble();

      final contentWidth = (constraints.maxWidth * 0.62)
          .clamp(220.0, 280.0)
          .toDouble();

      return Center(
        child: SizedBox(
          width: contentWidth,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: PixelWordmark(size: logoSize),
              ),
              SizedBox(height: compact ? 16 : 24),
              SizedBox(
                height: gamepadHeight,
                width:
                    gamepadHeight *
                    PixelGamepad.designSize.width /
                    PixelGamepad.designSize.height,
                child: const FittedBox(
                  fit: BoxFit.contain,
                  child: PixelGamepad(),
                ),
              ),
              SizedBox(height: compact ? 10 : 16),
              Text('CODE.', style: pixel(taglineSize, Colors.white)),
              Text('CONNECT.', style: pixel(taglineSize, Colors.white)),
              Text('LEVEL UP.', style: pixel(taglineSize, C.gold)),
              SizedBox(height: compact ? 12 : 20),
              Text('© Codenect', style: inter(compact ? 8 : 10, C.muted)),
            ],
          ),
        ),
      );
    },
  );
}

/// Pixel-art gamepad icon: a lavender stepped pill with a white plus and a
/// yellow and a pink button, as in the login design.
class PixelGamepad extends StatelessWidget {
  const PixelGamepad({super.key});

  /// The painter's design size, shadow included.
  static const designSize = Size(130, 82);

  @override
  Widget build(BuildContext context) =>
      const CustomPaint(size: designSize, painter: _GamepadPainter());
}

class _GamepadPainter extends CustomPainter {
  const _GamepadPainter();

  static const _cell = 6.0;
  static const _outline = 2.0;
  static const _origin = Offset(2, 2);
  static const _ink = Color(0xFF0D0620);
  static const _shadow = Color(0xFF0E0722);
  static const _body = Color(0xFF8F6BFF);
  static const _highlight = Color(0xFFCDBBFF);
  static const _shade = Color(0xFF6A45D6);
  static const _shadeEdge = Color(0xFF5A38C4);

  /// The body, one character per 6 px cell (from the login design):
  /// h = highlight, b = body, s = shade, e = shade edge.
  static const _rows = [
    '..hhhhhhhhhhhhhhhh..',
    '.hbbbbbbbbbbbbbbbbh.',
    'hbbbbbbbbbbbbbbbbbbh',
    'bbbbbbbbbbbbbbbbbbbb',
    'bbbbbbbbbbbbbbbbbbbb',
    'bbbbbbbbbbbbbbbbbbbb',
    'bbbbbbbbbbbbbbbbbbbb',
    'bbbbbbbbbbbbbbbbbbbb',
    'bbbbbbbbbbbbbbbbbbbb',
    'esssssssssssssssssse',
    '.ebbbbbbbbbbbbbbbbe.',
    '..eeeeeeeeeeeeeeee..',
  ];

  static Rect _cellRect(int column, int row) => Rect.fromLTWH(
    _origin.dx + column * _cell,
    _origin.dy + row * _cell,
    _cell,
    _cell,
  );

  static Paint _fill(Color color) => Paint()
    ..isAntiAlias = false
    ..color = color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(
      size.width / PixelGamepad.designSize.width,
      size.height / PixelGamepad.designSize.height,
    );

    final cells = <(Rect, String)>[
      for (var row = 0; row < _rows.length; row++)
        for (var column = 0; column < _rows[row].length; column++)
          if (_rows[row][column] != '.')
            (_cellRect(column, row), _rows[row][column]),
    ];

    // Drop shadow, then the 2 px outline: every cell grown by the outline
    // width, which gives the stepped pixel corners.
    final shadow = _fill(_shadow);
    final outline = _fill(_ink);
    for (final (rect, _) in cells) {
      canvas.drawRect(rect.inflate(_outline).shift(const Offset(6, 6)), shadow);
    }
    for (final (rect, _) in cells) {
      canvas.drawRect(rect.inflate(_outline), outline);
    }
    for (final (rect, kind) in cells) {
      canvas.drawRect(
        // A hair of overlap so neighbouring cells never show seams.
        rect.inflate(0.25),
        _fill(switch (kind) {
          'h' => _highlight,
          's' => _shade,
          'e' => _shadeEdge,
          _ => _body,
        }),
      );
    }

    // Plus: a dark outline with a white cross inside.
    const vertical = Rect.fromLTRB(24, 18, 40, 58);
    const horizontal = Rect.fromLTRB(12, 30, 52, 46);
    canvas
      ..drawRect(vertical, outline)
      ..drawRect(horizontal, outline);
    final white = _fill(Colors.white);
    canvas
      ..drawRect(vertical.deflate(2.5), white)
      ..drawRect(horizontal.deflate(2.5), white);

    // Buttons: light top half, saturated bottom half.
    void button(Rect rect, Color light, Color base) {
      canvas
        ..drawRect(rect, _fill(base))
        ..drawRect(
          Rect.fromLTWH(rect.left, rect.top, rect.width, rect.height / 2),
          _fill(light),
        );
    }

    button(
      const Rect.fromLTWH(79, 20, 12, 12),
      const Color(0xFFFFF0A8),
      const Color(0xFFFFC933),
    );
    button(
      const Rect.fromLTWH(91, 37, 12, 12),
      const Color(0xFFFFD6EC),
      const Color(0xFFFF5FB0),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class _NativeAuthPanel extends StatelessWidget {
  const _NativeAuthPanel({
    required this.formKey,
    required this.email,
    required this.password,
    required this.confirmPassword,
    required this.busy,
    required this.compact,
    required this.narrow,
    required this.isSignUp,
    required this.isRecoveringPassword,
    required this.hasPasswordResetCode,
    required this.recoveryEmailSent,
    required this.recoveryEmailResent,
    required this.passwordUpdated,
    required this.resetCodeExpired,
    required this.passwordVisible,
    required this.confirmPasswordVisible,
    required this.onSubmit,
    required this.onSwitchMode,
    required this.onGoogle,
    required this.onFacebook,
    required this.onOpenRecovery,
    required this.onReturnToLogin,
    required this.onResendReset,
    required this.onOfflineMode,
    required this.onTogglePassword,
    required this.onToggleConfirmPassword,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController email;
  final TextEditingController password;
  final TextEditingController confirmPassword;
  final bool busy;
  final bool compact;
  final bool narrow;
  final bool isSignUp;
  final bool isRecoveringPassword;
  final bool hasPasswordResetCode;
  final bool recoveryEmailSent;
  final bool recoveryEmailResent;
  final bool passwordUpdated;
  final bool resetCodeExpired;
  final bool passwordVisible;
  final bool confirmPasswordVisible;
  final VoidCallback onSubmit;
  final ValueChanged<bool> onSwitchMode;
  final VoidCallback onGoogle;
  final VoidCallback onFacebook;
  final VoidCallback onOpenRecovery;
  final VoidCallback onReturnToLogin;
  final VoidCallback onResendReset;
  final VoidCallback? onOfflineMode;
  final VoidCallback onTogglePassword;
  final VoidCallback onToggleConfirmPassword;

  double get _fontScale => compact ? 1 : 1.15;

  String? _validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    return trimmed.isNotEmpty &&
            RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(trimmed)
        ? null
        : 'Enter a valid email address.';
  }

  String? _validatePassword(String? value) =>
      (value?.length ?? 0) >= 6 ? null : 'Use at least 6 characters.';

  String? _validateConfirmation(String? value) =>
      value == password.text ? null : 'Passwords do not match.';

  Widget _field({
    Key? key,
    required String label,
    required TextEditingController controller,
    required String hint,
    required String? Function(String?) validator,
    TextInputType? keyboardType,
    bool obscure = false,
    bool visible = false,
    VoidCallback? onToggleVisibility,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: pixel(8 * _fontScale, C.gold)),
        const SizedBox(height: 7),
        TextFormField(
          key: key,
          controller: controller,
          validator: validator,
          keyboardType: keyboardType,
          obscureText: obscure && !visible,
          textInputAction: TextInputAction.next,
          style: inter(11 * _fontScale, Colors.white),
          cursorColor: C.gold,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: inter(10 * _fontScale, C.hint),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 11,
            ),
            filled: true,
            fillColor: C.ink,
            enabledBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: C.violetDark, width: 1.5),
            ),
            focusedBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: C.violet, width: 2),
            ),
            errorBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: C.pink, width: 1.5),
            ),
            focusedErrorBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: C.pink, width: 2),
            ),
            errorMaxLines: 2,
            suffixIcon: obscure
                ? IconButton(
                    onPressed: onToggleVisibility,
                    tooltip: visible ? 'Hide password' : 'Show password',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 24,
                      minHeight: 24,
                    ),
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      visible ? Icons.visibility_off : Icons.visibility,
                      size: 16,
                    ),
                  )
                : null,
            suffixIconConstraints: const BoxConstraints.tightFor(
              width: 30,
              height: 30,
            ),
          ),
        ),
      ],
    );
  }

  Widget _fieldRow(Widget first, Widget second) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(child: first),
      SizedBox(width: compact ? 10 : 14),
      Expanded(child: second),
    ],
  );

  Widget _header(String title, String subtitle) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title.toUpperCase(),
        style: pixel(13 * _fontScale, C.gold, spacing: 0.4),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      SizedBox(height: compact ? 5 : 8),
      Text(
        subtitle,
        style: inter(10 * _fontScale, C.text),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
    ],
  );

  Widget _primaryButton(String label, {VoidCallback? onPressed, Key? key}) =>
      PressStartButton(
        key: key,
        onPressed: onPressed ?? onSubmit,
        label: label.toUpperCase(),
        semanticLabel: label,
        busy: busy,
        compact: true,
      );

  Widget _link(String label, VoidCallback onPressed) => TextButton(
    onPressed: busy ? null : onPressed,
    style: TextButton.styleFrom(
      foregroundColor: C.violetLight,
      textStyle: inter(9 * _fontScale, C.violetLight, weight: FontWeight.w600),
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
      minimumSize: Size.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
    child: Text(label),
  );

  Widget _footer(Widget child) => Padding(
    padding: EdgeInsets.only(top: compact ? 4 : 7),
    child: SizedBox(width: double.infinity, child: child),
  );

  /// Google and Facebook, then the "or use email" line. On the login form they
  /// sign in; on the create account form they create the account.
  List<Widget> _socialButtons() => [
    _fieldRow(
      SocialButton(
        label: 'Google',
        icon: GoogleAuthIcon(size: compact ? 15 : 18),
        onPressed: onGoogle,
        enabled: !busy,
        height: compact ? 36 : 42,
      ),
      SocialButton(
        label: 'Facebook',
        icon: FacebookAuthIcon(size: compact ? 15 : 18),
        onPressed: onFacebook,
        enabled: !busy,
        height: compact ? 36 : 42,
      ),
    ),
    SizedBox(height: compact ? 5 : 8),
    Row(
      children: [
        const Expanded(child: Divider(color: C.violetDark)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text('or use email', style: inter(9 * _fontScale, C.muted)),
        ),
        const Expanded(child: Divider(color: C.violetDark)),
      ],
    ),
  ];

  Widget _loginForm() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _header('Player Login', 'Welcome back. Your team is waiting.'),
      SizedBox(height: compact ? 8 : 13),
      ..._socialButtons(),
      SizedBox(height: compact ? 4 : 7),
      _fieldRow(
        _field(
          key: const ValueKey('login-email'),
          label: 'Email',
          controller: email,
          hint: 'you@example.com',
          validator: _validateEmail,
          keyboardType: TextInputType.emailAddress,
        ),
        _field(
          key: const ValueKey('login-password'),
          label: 'Password',
          controller: password,
          hint: 'Enter password',
          validator: _validatePassword,
          obscure: true,
          visible: passwordVisible,
          onToggleVisibility: onTogglePassword,
        ),
      ),
      SizedBox(height: compact ? 7 : 11),
      _primaryButton('Press start'),
      // Only for an account that has signed in on this phone before.
      if (onOfflineMode != null) ...[
        SizedBox(height: compact ? 5 : 8),
        _OfflineModeButton(onPressed: onOfflineMode, compact: true),
      ],
      _footer(
        narrow
            ? Row(
                children: [
                  Expanded(child: _link('Forgot password?', onOpenRecovery)),
                  Expanded(
                    child: _link('Create account', () => onSwitchMode(true)),
                  ),
                ],
              )
            : Column(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: _link('Forgot password?', onOpenRecovery),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: _link(
                      'New player? Create account',
                      () => onSwitchMode(true),
                    ),
                  ),
                ],
              ),
      ),
    ],
  );

  Widget _signUpForm() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _header('Create account', 'Join Codenect. Your next level starts here.'),
      SizedBox(height: compact ? 8 : 13),
      ..._socialButtons(),
      SizedBox(height: compact ? 4 : 7),
      // No player name here: it is chosen with the character.
      _field(
        key: const ValueKey('auth-email'),
        label: 'Email',
        controller: email,
        hint: 'you@example.com',
        validator: _validateEmail,
        keyboardType: TextInputType.emailAddress,
      ),
      SizedBox(height: compact ? 7 : 10),
      _fieldRow(
        _field(
          key: const ValueKey('create-password'),
          label: 'Password',
          controller: password,
          hint: 'At least 6 characters',
          validator: _validatePassword,
          obscure: true,
          visible: passwordVisible,
          onToggleVisibility: onTogglePassword,
        ),
        _field(
          key: const ValueKey('confirm-password'),
          label: 'Confirm password',
          controller: confirmPassword,
          hint: 'Type it again',
          validator: _validateConfirmation,
          obscure: true,
          visible: confirmPasswordVisible,
          onToggleVisibility: onToggleConfirmPassword,
        ),
      ),
      SizedBox(height: compact ? 7 : 11),
      _primaryButton('Create account', key: const ValueKey('auth-submit')),
      _footer(
        Center(
          child: _link('Already a player? Log in', () => onSwitchMode(false)),
        ),
      ),
    ],
  );

  Widget _recoveryForm() {
    if (passwordUpdated) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header('Password updated', 'Your password is ready to use.'),
          const SizedBox(height: 20),
          _primaryButton('Back to login', onPressed: onReturnToLogin),
        ],
      );
    }

    if (resetCodeExpired) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header('Reset link expired', 'Request a new link to continue.'),
          const SizedBox(height: 20),
          _primaryButton('Request new reset link', onPressed: onResendReset),
          _footer(Center(child: _link('Back to login', onReturnToLogin))),
        ],
      );
    }

    if (hasPasswordResetCode) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header(
            'Choose new password',
            'Enter a new password for your account.',
          ),
          const SizedBox(height: 14),
          _fieldRow(
            _field(
              key: const ValueKey('create-password'),
              label: 'New password',
              controller: password,
              hint: 'New password',
              validator: _validatePassword,
              obscure: true,
              visible: passwordVisible,
              onToggleVisibility: onTogglePassword,
            ),
            _field(
              key: const ValueKey('confirm-password'),
              label: 'Confirm password',
              controller: confirmPassword,
              hint: 'Re-enter new password',
              validator: _validateConfirmation,
              obscure: true,
              visible: confirmPasswordVisible,
              onToggleVisibility: onToggleConfirmPassword,
            ),
          ),
          const SizedBox(height: 14),
          _primaryButton('Save new password'),
          _footer(Center(child: _link('Back to login', onReturnToLogin))),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _header(
          recoveryEmailSent ? 'Check your email' : 'Password recovery',
          recoveryEmailSent
              ? 'We sent a reset link to your email address.'
              : 'Enter your email and we will send a reset link.',
        ),
        if (recoveryEmailSent) ...[
          const SizedBox(height: 16),
          _primaryButton(
            recoveryEmailResent ? 'Resend link' : 'Send again',
            onPressed: onResendReset,
          ),
        ] else ...[
          const SizedBox(height: 16),
          _field(
            key: const ValueKey('auth-email'),
            label: 'Email',
            controller: email,
            hint: 'you@example.com',
            validator: _validateEmail,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 14),
          _primaryButton('Send reset link'),
        ],
        _footer(Center(child: _link('Back to login', onReturnToLogin))),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: C.panel.withValues(alpha: 0.96),
      border: Border.all(color: C.violet, width: 2.5),
      boxShadow: const [
        BoxShadow(color: C.ink, offset: Offset(6, 6), blurRadius: 0),
      ],
    ),
    child: Padding(
      padding: EdgeInsets.all(compact ? 14 : 20),
      child: Form(
        key: formKey,
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: isRecoveringPassword
              ? _recoveryForm()
              : isSignUp
              ? _signUpForm()
              : _loginForm(),
        ),
      ),
    ),
  );
}

// ----------------------------- Login card ----------------------------------
class LegacyLoginCard extends StatelessWidget {
  const LegacyLoginCard({
    super.key,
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
                        if (onOfflineMode != null) ...[
                          _OfflineModeButton(
                            onPressed: onOfflineMode,
                            compact: compact,
                          ),
                          SizedBox(height: compact ? 6 : 12),
                        ],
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
        if (onOfflineMode != null) ...[
          Expanded(
            flex: 5,
            child: _OfflineModeButton(onPressed: onOfflineMode, compact: true),
          ),
          const SizedBox(width: 8),
        ],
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

class LegacyAuthScene extends StatelessWidget {
  const LegacyAuthScene({
    super.key,
    required this.formKey,
    required this.email,
    required this.password,
    required this.confirmPassword,
    required this.playerName,
    required this.busy,
    required this.isSignUp,
    required this.isRecoveringPassword,
    required this.hasPasswordResetCode,
    required this.recoveryEmailSent,
    required this.passwordUpdated,
    required this.resetCodeExpired,
    required this.validationAttempted,
    required this.passwordVisible,
    required this.confirmPasswordVisible,
    required this.onSubmit,
    required this.onSwitchMode,
    required this.onGoogle,
    required this.onFacebook,
    required this.onOpenRecovery,
    required this.onReturnToLogin,
    required this.onResendReset,
    required this.onOfflineMode,
    required this.onTogglePassword,
    required this.onToggleConfirmPassword,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController email;
  final TextEditingController password;
  final TextEditingController confirmPassword;
  final TextEditingController playerName;
  final bool busy;
  final bool isSignUp;
  final bool isRecoveringPassword;
  final bool hasPasswordResetCode;
  final bool recoveryEmailSent;
  final bool passwordUpdated;
  final bool resetCodeExpired;
  final bool validationAttempted;
  final bool passwordVisible;
  final bool confirmPasswordVisible;
  final VoidCallback onSubmit;
  final ValueChanged<bool> onSwitchMode;
  final VoidCallback onGoogle;
  final VoidCallback onFacebook;
  final VoidCallback onOpenRecovery;
  final VoidCallback onReturnToLogin;
  final VoidCallback onResendReset;
  final VoidCallback? onOfflineMode;
  final VoidCallback onTogglePassword;
  final VoidCallback onToggleConfirmPassword;

  String? _validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    return trimmed.isNotEmpty &&
            RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(trimmed)
        ? null
        : 'Enter a valid email address.';
  }

  String? _validatePassword(String? value) =>
      (value?.length ?? 0) >= 6 ? null : 'Use at least 6 characters.';

  String? _validateName(String? value) =>
      value?.trim().isNotEmpty == true ? null : 'Enter a player name.';

  String? _validateConfirmPassword(String? value) =>
      value == password.text ? null : 'Passwords do not match.';

  Widget _field({
    required String keyName,
    required TextEditingController controller,
    required String hint,
    required double top,
    required String? Function(String?) validator,
    bool obscure = false,
    TextInputType? keyboardType,
  }) {
    return Positioned(
      left: 468,
      top: top,
      width: 292,
      height: 34,
      child: TextFormField(
        key: ValueKey(keyName),
        controller: controller,
        validator: (value) => validator(value) == null ? null : ' ',
        obscureText: obscure,
        keyboardType: keyboardType,
        textInputAction: TextInputAction.next,
        style: GoogleFonts.inter(fontSize: 12, color: Colors.white),
        cursorColor: C.gold,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.inter(fontSize: 11, color: C.muted),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
          filled: true,
          fillColor: const Color(0xB8160E33),
          border: const OutlineInputBorder(
            borderSide: BorderSide(color: C.violet, width: 1),
          ),
          enabledBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: C.violet, width: 1),
          ),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: C.gold, width: 1.5),
          ),
          errorBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: C.pink, width: 1),
          ),
          focusedErrorBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: C.pink, width: 1.5),
          ),
          errorStyle: const TextStyle(fontSize: 0.1, height: 0.1),
        ),
      ),
    );
  }

  Widget _action({
    required String label,
    required Rect bounds,
    required VoidCallback? onPressed,
  }) {
    return Positioned.fromRect(
      rect: bounds,
      child: Semantics(
        button: true,
        enabled: onPressed != null,
        label: label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            child: Center(
              child: Opacity(
                opacity: 0.01,
                child: Text(label, maxLines: 1, overflow: TextOverflow.clip),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _passwordToggle({
    required double top,
    required bool visible,
    required VoidCallback onPressed,
    required String tooltip,
  }) => Positioned(
    left: 728,
    top: top,
    width: 30,
    height: 34,
    child: IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      padding: EdgeInsets.zero,
      iconSize: 16,
      color: C.gold,
      icon: Icon(visible ? Icons.visibility_off : Icons.visibility),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final isResetForm =
        isRecoveringPassword &&
        hasPasswordResetCode &&
        !recoveryEmailSent &&
        !resetCodeExpired;
    final showEmail =
        !passwordUpdated &&
        !resetCodeExpired &&
        (!isRecoveringPassword ||
            (!hasPasswordResetCode && !recoveryEmailSent));
    final showPasswordForm =
        !passwordUpdated &&
        !resetCodeExpired &&
        !recoveryEmailSent &&
        (!isRecoveringPassword || isResetForm);

    return Stack(
      fit: StackFit.expand,
      children: [
        const SizedBox.expand(),
        Form(
          key: formKey,
          child: Stack(
            children: [
              if (!passwordUpdated && !resetCodeExpired && showEmail)
                _field(
                  keyName: isSignUp || isRecoveringPassword
                      ? 'auth-email'
                      : 'login-email',
                  controller: email,
                  hint: 'Email address',
                  top: isSignUp
                      ? 178
                      : isRecoveringPassword
                      ? 226
                      : 180,
                  validator: _validateEmail,
                  keyboardType: TextInputType.emailAddress,
                ),
              if (!passwordUpdated && isSignUp && !isRecoveringPassword)
                _field(
                  keyName: 'create-name',
                  controller: playerName,
                  hint: 'Player name',
                  top: 136,
                  validator: _validateName,
                ),
              if (showPasswordForm && (!isSignUp || isRecoveringPassword))
                _field(
                  keyName: isRecoveringPassword
                      ? 'new-password'
                      : 'login-password',
                  controller: password,
                  hint: isRecoveringPassword ? 'New password' : 'Password',
                  top: isRecoveringPassword ? 198 : 222,
                  validator: _validatePassword,
                  obscure: !passwordVisible,
                ),
              if (isSignUp && !isRecoveringPassword && !passwordUpdated) ...[
                _field(
                  keyName: 'create-password',
                  controller: password,
                  hint: 'Password',
                  top: 220,
                  validator: _validatePassword,
                  obscure: !passwordVisible,
                ),
                _field(
                  keyName: 'confirm-password',
                  controller: confirmPassword,
                  hint: 'Confirm password',
                  top: 262,
                  validator: _validateConfirmPassword,
                  obscure: !confirmPasswordVisible,
                ),
              ],
              if (isRecoveringPassword &&
                  _passwordResetCodePresent &&
                  !resetCodeExpired &&
                  !passwordUpdated)
                _field(
                  keyName: 'confirm-new-password',
                  controller: confirmPassword,
                  hint: 'Confirm new password',
                  top: 240,
                  validator: _validateConfirmPassword,
                  obscure: !confirmPasswordVisible,
                ),
              if (!passwordUpdated && !resetCodeExpired && showPasswordForm)
                _passwordToggle(
                  top: isRecoveringPassword
                      ? 198
                      : isSignUp
                      ? 220
                      : 222,
                  visible: passwordVisible,
                  onPressed: onTogglePassword,
                  tooltip: passwordVisible ? 'Hide password' : 'Show password',
                ),
              if (((isSignUp && !isRecoveringPassword) ||
                      _passwordResetCodePresent) &&
                  !passwordUpdated &&
                  !resetCodeExpired)
                _passwordToggle(
                  top: isRecoveringPassword ? 240 : 262,
                  visible: confirmPasswordVisible,
                  onPressed: onToggleConfirmPassword,
                  tooltip: confirmPasswordVisible
                      ? 'Hide confirm password'
                      : 'Show confirm password',
                ),
              if (!passwordUpdated && !resetCodeExpired)
                _action(
                  label: isRecoveringPassword
                      ? _passwordResetCodePresent
                            ? 'Save new password'
                            : recoveryEmailSent
                            ? 'Resend reset link'
                            : 'Send reset link'
                      : isSignUp
                      ? 'Create account'
                      : 'PRESS START',
                  bounds: Rect.fromLTWH(
                    466,
                    isSignUp
                        ? 303
                        : isRecoveringPassword && _passwordResetCodePresent
                        ? 282
                        : 268,
                    296,
                    35,
                  ),
                  onPressed: busy
                      ? null
                      : isRecoveringPassword && recoveryEmailSent
                      ? onResendReset
                      : onSubmit,
                ),
              if (passwordUpdated)
                _action(
                  label: 'Back to login',
                  bounds: const Rect.fromLTWH(466, 268, 296, 35),
                  onPressed: onReturnToLogin,
                ),
              if (resetCodeExpired) ...[
                _action(
                  label: 'Request new reset link',
                  bounds: const Rect.fromLTWH(466, 268, 296, 35),
                  onPressed: busy ? null : onResendReset,
                ),
                _action(
                  label: 'Back to login',
                  bounds: const Rect.fromLTWH(466, 309, 296, 32),
                  onPressed: onReturnToLogin,
                ),
              ],
              if (!isSignUp && !isRecoveringPassword && !passwordUpdated) ...[
                Positioned(
                  left: 466,
                  top: 309,
                  width: 140,
                  height: 30,
                  child: SocialButton(
                    label: 'Google',
                    icon: const GoogleAuthIcon(size: 14),
                    onPressed: onGoogle,
                    enabled: !busy,
                    height: 28,
                  ),
                ),
                Positioned(
                  left: 614,
                  top: 309,
                  width: 146,
                  height: 30,
                  child: SocialButton(
                    label: 'Facebook',
                    icon: const FacebookAuthIcon(size: 14),
                    onPressed: onFacebook,
                    enabled: !busy,
                    height: 28,
                  ),
                ),
                _action(
                  label: 'Forgot password?',
                  bounds: const Rect.fromLTWH(466, 344, 142, 28),
                  onPressed: busy ? null : onOpenRecovery,
                ),
                _action(
                  label: 'Create account',
                  bounds: const Rect.fromLTWH(614, 344, 146, 28),
                  onPressed: busy ? null : () => onSwitchMode(true),
                ),
                if (onOfflineMode != null)
                  _action(
                    label: 'Play offline',
                    bounds: const Rect.fromLTWH(466, 366, 294, 22),
                    onPressed: busy ? null : onOfflineMode,
                  ),
              ],
              if (isSignUp && !isRecoveringPassword && !passwordUpdated)
                _action(
                  label: 'Back to login',
                  bounds: const Rect.fromLTWH(466, 344, 294, 28),
                  onPressed: busy ? null : () => onSwitchMode(false),
                ),
              if (validationAttempted)
                Positioned(
                  left: 468,
                  top: 340,
                  width: 292,
                  height: 22,
                  child: Text(
                    _validationMessage(),
                    style: inter(9, C.pink, weight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  bool get _passwordResetCodePresent =>
      isRecoveringPassword && hasPasswordResetCode;

  String _validationMessage() {
    if (isSignUp && playerName.text.trim().isEmpty) {
      return 'Enter a player name.';
    }
    if (_validateEmail(email.text) != null) {
      return 'Enter a valid email address.';
    }
    if (_validatePassword(password.text) != null) {
      return 'Use at least 6 characters.';
    }
    if ((isSignUp || _passwordResetCodePresent) &&
        _validateConfirmPassword(confirmPassword.text) != null) {
      return 'Passwords do not match.';
    }
    return '';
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
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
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
  const LoginPage({
    super.key,
    super.onOfflineMode,
    super.initialPasswordResetCode,
    super.initialResetExpired,
  });
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key, this.store});

  /// The phone's save database; the shared one unless a test passes another.
  final OfflineGameProgressStore? store;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

/// Decides between signing in, playing online and playing offline.
///
///  - A player who never signed in on this phone must sign up or sign in;
///    "Play offline" isn't offered.
///  - Once an account has signed in here (and made a character), it can be
///    played offline: progress is saved on the phone and synced to Firebase
///    when the player is online again.
class _AuthGateState extends State<AuthGate> {
  OfflineGameProgressStore get _store =>
      widget.store ?? OfflineGameProgressStore.instance;

  RememberedAccount? _offlineAccount;
  RememberedAccount? _playingOffline;

  @override
  void initState() {
    super.initState();
    _loadRememberedAccount();
  }

  Future<void> _loadRememberedAccount() async {
    try {
      final account = await _store.lastAccount();
      if (!mounted) return;
      setState(
        () => _offlineAccount = PlayerConfig.tryParse(account?.player) == null
            ? null
            : account,
      );
    } on Object catch (error) {
      debugPrint('Could not read the remembered account: $error');
    }
  }

  void _enterOfflineMode() {
    final account = _offlineAccount;
    if (account == null) return;
    setState(() => _playingOffline = account);
  }

  void _returnOnline() {
    setState(() => _playingOffline = null);
    _loadRememberedAccount();
  }

  @override
  Widget build(BuildContext context) {
    final uri = Uri.base;
    if (uri.queryParameters['mode'] == 'resetPassword') {
      final code = uri.queryParameters['oobCode'];
      return LoginPage(
        initialPasswordResetCode: code,
        initialResetExpired: code == null || code.isEmpty,
      );
    }

    final offline = _playingOffline;
    final offlinePlayer = PlayerConfig.tryParse(offline?.player);
    if (offline != null && offlinePlayer != null) {
      return OfflineModeGate(
        accountUserId: offline.userId,
        player: offlinePlayer,
        onConnectAccount: _returnOnline,
      );
    }

    final canPlayOffline = _offlineAccount != null;
    return ValueListenableBuilder<bool>(
      valueListenable: AuthDatabase.instance.checkingAccount,
      builder: (context, checking, _) =>
          _signedInOrLogin(checking: checking, canPlayOffline: canPlayOffline),
    );
  }

  Widget _signedInOrLogin({
    required bool checking,
    required bool canPlayOffline,
  }) {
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
                      friendlyError(
                        snapshot.error!,
                        action: 'check your sign-in status',
                      ),
                      style: inter(16, Colors.white),
                      textAlign: TextAlign.center,
                    ),
                    if (canPlayOffline) ...[
                      const SizedBox(height: 16),
                      FilledButton.tonal(
                        onPressed: _enterOfflineMode,
                        child: const Text('Play offline'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        }
        // A Google / Facebook login being checked, or just refused, is not in
        // yet (the stream reports a sign-out a moment later).
        if (!snapshot.hasData ||
            checking ||
            AuthDatabase.instance.currentUser == null) {
          return LoginPage(
            onOfflineMode: canPlayOffline ? _enterOfflineMode : null,
          );
        }
        return _PlayerGate(
          key: ValueKey(snapshot.data!.uid),
          user: snapshot.data!,
          store: _store,
        );
      },
    );
  }
}

/// Decides what a signed-in user sees:
///  - no saved character  -> CreatePlayerScreen, then the lobby
///  - saved character     -> lobby directly
///
/// Firebase keeps the account signed in on the phone, so this also runs
/// without internet. The character then comes from the phone, the game saves
/// to SQLite, and everything syncs once the connection is back.
/// How long after a save on the phone the progress goes to Firestore (saves
/// close together are sent once).
const liveSyncDelay = Duration(seconds: 4);

class _PlayerGate extends StatefulWidget {
  const _PlayerGate({super.key, required this.user, required this.store});

  final User user;
  final OfflineGameProgressStore store;

  @override
  State<_PlayerGate> createState() => _PlayerGateState();
}

class _PlayerGateState extends State<_PlayerGate> {
  static const _onlineTimeout = Duration(seconds: 12);

  late Future<PlayerConfig?> _load = _loadPlayer();
  PlayerConfig? _justCreated;
  StreamSubscription<List<ConnectivityResult>>? _connectivity;
  bool _offline = false;
  Map<String, dynamic>? _cloudProgress;
  bool _cloudProgressLoaded = false;
  bool _warnedCloudProgressAhead = false;

  String get _uid => widget.user.uid;

  DocumentReference<Map<String, dynamic>> get _doc =>
      FirebaseFirestore.instance.collection('users').doc(_uid);

  @override
  void initState() {
    super.initState();
    _connectivity = Connectivity().onConnectivityChanged.listen((results) {
      if (results.any((result) => result != ConnectivityResult.none)) {
        _syncSave().then((_) => _syncProgress());
      }
    }, onError: (Object _) {});
    // While the student plays, every save on the phone is also sent to
    // Firestore a few seconds later, so the admin website stays current.
    _saves = GameState.progressSaved
        .where((userId) => userId == _uid)
        .listen((_) => _scheduleLiveSync());
  }

  StreamSubscription<String>? _saves;
  Timer? _liveSync;
  bool _liveSyncRunning = false;

  void _scheduleLiveSync() {
    if (_offline) return;
    _liveSync?.cancel();
    _liveSync = Timer(liveSyncDelay, () async {
      if (!mounted || _liveSyncRunning) return;
      _liveSyncRunning = true;
      try {
        await _syncSave();
        await _syncProgress(checkRank: false);
      } finally {
        _liveSyncRunning = false;
      }
    });
  }

  @override
  void dispose() {
    _connectivity?.cancel();
    _saves?.cancel();
    _liveSync?.cancel();
    super.dispose();
  }

  Future<PlayerConfig?> _loadPlayer() async {
    await widget.store.initialize();
    final cached = PlayerConfig.tryParse(
      (await widget.store.account(_uid))?.player,
    );
    try {
      final player = await _loadPlayerOnline().timeout(_onlineTimeout);
      await widget.store.rememberAccount(
        _uid,
        email: widget.user.email,
        player: player?.toJson(),
      );
      _offline = false;
      if (player != null || _isAdmin) {
        await AccountService.instance.logActivity(
          _uid,
          type: ActivityType.signIn,
          title: 'Signed in',
          detail: 'Your account was opened on this device.',
        );
        _stats = await _loadStats();
      }
      return player;
    } on _AccountRemoved {
      // This phone stops opening the account offline too.
      await widget.store.forgetOfflinePlayer(_uid);
      rethrow;
    } on Object {
      // No internet: an account that already made its character keeps
      // playing from the phone. A brand-new account has to finish signing up
      // online first.
      if (cached == null) rethrow;
      _offline = true;
      // Kept so the progress is sent as soon as the internet is back.
      _player = cached;
      _stats = await _loadStats();
      // Said once per launch; after that the offline icon shows it.
      // Checked first: the message only shows when really offline.
      unawaited(
        ConnectionStatus.instance.announceOffline().then((show) {
          if (!show) return;
          _showMessage(
            "You're offline. Progress is saved on this phone and syncs when "
            "you're back online.",
          );
        }),
      );
      return cached;
    }
  }

  Future<PlayerConfig?> _loadPlayerOnline() async {
    // Removed players may not sign in; the admin uses the website.
    final status = await _cloud.status(_uid);
    if (status == AccountStatus.removed) throw const _AccountRemoved();
    _isAdmin = status == AccountStatus.admin;
    ConnectionStatus.instance.reportOnline();
    if (_isAdmin) return null;
    final snap = await _doc.get(const GetOptions(source: Source.server));
    final data = snap.data();
    final progress = data?['progress'];
    _cloudProgress = progress is Map
        ? Map<String, dynamic>.from(progress)
        : null;
    _cloudProgressLoaded = true;
    await OfflineProgressSyncService.instance.syncToAccount(_uid);
    // Bring this phone's save up to date (e.g. progress from another phone).
    await CloudSaveSyncService.instance.sync(_uid);
    final player = PlayerConfig.tryParse(data?['player']);
    _player = player;
    if (player != null) unawaited(_syncProgress());
    return player;
  }

  bool _isAdmin = false;
  PlayerConfig? _player;
  final ProgressCloud _cloud = FirestoreProgressCloud();

  /// Copies the phone's progress (SQLite) to Firebase in a readable form,
  /// so the admin sees it, and updates the player's rank.
  ///
  /// [checkRank] reads the ranks to announce a new place; the live sync
  /// during play skips it (it reads up to 200 documents).
  Future<void> _syncProgress({bool checkRank = true}) async {
    final player = _justCreated ?? _player;
    if (player == null) return;
    try {
      final stats = await PlayerStatsService(store: widget.store).load(_uid);
      final cloudProgress = await _loadCloudProgress();
      if (cloudProgress != null &&
          cloudProgressIsAheadOfLocal(stats, cloudProgress)) {
        debugPrint(
          'Skipped progress upload: cloud progress is ahead of this device.',
        );
        if (!_warnedCloudProgressAhead) {
          _warnedCloudProgressAhead = true;
          _showMessage(
            'More progress is saved online than on this phone. Ask your '
            'admin to restore it before continuing.',
          );
        }
        return;
      }
      await _cloud.uploadProgress(
        _uid,
        player: player,
        stats: stats,
        email: widget.user.email,
      );
      _cloudProgress = Map<String, dynamic>.from(progressDocument(stats));
      // Ranks show the character name only, never the real name.
      await _cloud.uploadLeaderboardEntry(
        LeaderboardEntry(
          userId: _uid,
          characterName: player.name,
          section: player.section,
          points: stats.points,
          level: stats.level,
          tasksDone: stats.tasksDone,
          wrongAnswers: stats.wrongAnswers,
          pointsReachedAt: await pointsReachedAt(
            widget.store,
            _uid,
            stats.points,
          ),
        ),
      );
      if (!checkRank) return;
      final ranks = await _cloud.leaderboard();
      final rank = LeaderboardEntry.rankOf(_uid, ranks);
      final climbed = rankEvent(_lastRank, rank, ranks.length);
      if (climbed != null) {
        await AccountService.instance.logActivity(
          _uid,
          type: climbed.type,
          title: climbed.title,
          detail: climbed.detail,
        );
        _showMessage(climbed.title);
      }
      _lastRank = rank;
    } on Object catch (error) {
      // Kept on the phone; sent the next time the player is online.
      debugPrint('Could not sync progress: $error');
    }
  }

  Future<Map<String, dynamic>?> _loadCloudProgress() async {
    if (!_cloudProgressLoaded) {
      final data = (await _doc.get(const GetOptions(source: Source.server)))
          .data();
      final progress = data?['progress'];
      _cloudProgress = progress is Map
          ? Map<String, dynamic>.from(progress)
          : null;
      _cloudProgressLoaded = true;
    }
    return _cloudProgress;
  }

  Future<void> _syncSave() async {
    try {
      await OfflineProgressSyncService.instance.syncToAccount(_uid);
    } on Object {
      // Kept on the phone; tried again later.
    }
    final outcome = await CloudSaveSyncService.instance.sync(_uid);
    if (outcome == CloudSyncOutcome.offline) {
      ConnectionStatus.instance.reportOffline();
      return;
    }
    ConnectionStatus.instance.reportOnline();
    if (_offline) {
      _offline = false;
      _showMessage('Back online. Your progress is synced.');
      await AccountService.instance.logActivity(
        _uid,
        type: ActivityType.progressSynced,
        title: 'Progress synced',
        detail: 'What you played offline is now saved to your account.',
      );
    }
  }

  /// Progress when the player last entered the game, to see what changed.
  PlayerStats? _stats;
  int? _lastRank;

  Future<PlayerStats?> _loadStats() async {
    try {
      return await PlayerStatsService(store: widget.store).load(_uid);
    } on Object {
      return null;
    }
  }

  /// After a game session: notify about tasks, points (the score log, also
  /// kept in Firestore), finished and unlocked levels; then sync.
  Future<void> _afterGame() async {
    final before = _stats;
    final now = await _loadStats();
    if (before != null && now != null) {
      final events = progressEvents(before, now);
      for (final event in events) {
        await AccountService.instance.logActivity(
          _uid,
          type: event.type,
          title: event.title,
          detail: event.detail,
        );
      }
      final big = events
          .where(
            (e) =>
                e.type == ActivityType.levelUnlocked ||
                e.type == ActivityType.levelComplete,
          )
          .lastOrNull;
      if (big != null) _showMessage(big.title);
    }
    if (now != null) _stats = now;
    await _syncSave();
    await _syncProgress();
  }

  void _showMessage(String message) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    });
  }

  Future<void> _savePlayer(PlayerConfig player) async {
    // Every new account (email, Google or Facebook) agrees to the privacy
    // and security rules before starting.
    final agreed = await showPrivacySecurityDialog(context, askToAgree: true);
    if (!agreed || !mounted) return;
    try {
      await _doc.set({
        'player': player.toJson(),
        'privacyAcceptedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      await widget.store.rememberAccount(
        _uid,
        email: widget.user.email,
        player: player.toJson(),
      );
      await AccountService.instance.logActivity(
        _uid,
        type: ActivityType.accountCreated,
        title: 'Welcome to Codenect, ${player.name}!',
        detail: 'Your character is ready. Start your adventure in the town.',
      );
      _stats = await _loadStats();
      if (!mounted) return;
      setState(() => _justCreated = player);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(friendlyError(error, action: 'save your character')),
        ),
      );
    }
  }

  Future<void> _signOut() async {
    // Upload the latest progress before leaving, if possible.
    await CloudSaveSyncService.instance.sync(_uid);
    await AccountService.instance.logActivity(
      _uid,
      type: ActivityType.signOut,
      title: 'Logged out',
    );
    // After logging out, this phone stops opening the account offline: the
    // next player has to sign in.
    try {
      await widget.store.forgetOfflinePlayer(_uid);
    } on Object catch (error) {
      debugPrint('Could not forget the offline player: $error');
    }
    try {
      await AuthDatabase.instance.signOut();
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(friendlyError(error, action: 'log out'))),
      );
    }
  }

  LobbyAccount get _account {
    final user = widget.user;
    final usesPassword = user.providerData.any(
      (p) => p.providerId == 'password',
    );
    return LobbyAccount(
      userId: _uid,
      email: user.email,
      emailVerified: !usesPassword || user.emailVerified,
      usesPassword: usesPassword,
      service: AccountService.instance,
      onProfileSaved: (player) {
        if (mounted) setState(() => _justCreated = player);
        unawaited(_syncProgress());
      },
    );
  }

  Widget _lobby(PlayerConfig player) => LobbyScreen(
    player: player,
    onSignOut: _signOut,
    userId: _uid,
    progressStore: SyncedGameProgressStore(userId: _uid),
    onReturnFromGame: _afterGame,
    account: _account,
  );

  @override
  Widget build(BuildContext context) {
    final created = _justCreated;
    if (created != null) return _lobby(created);
    return FutureBuilder<PlayerConfig?>(
      future: _load,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Scaffold(
            backgroundColor: C.ink,
            body: Center(child: CircularProgressIndicator(color: C.gold)),
          );
        }
        if (snap.error is _AccountRemoved) {
          return Scaffold(
            backgroundColor: C.ink,
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.block, color: C.gold, size: 40),
                    const SizedBox(height: 12),
                    Text(
                      'This account was removed by the Codenect admin. '
                      'If you think this is a mistake, contact your admin.',
                      key: const ValueKey('account-removed'),
                      style: inter(14, Colors.white),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => AuthDatabase.instance.signOut(),
                      child: const Text('OK'),
                    ),
                  ],
                ),
              ),
            ),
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
                      'Connect to the internet to finish setting up your '
                      'account. After that, you can also play offline.',
                      style: inter(14, Colors.white),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => setState(() => _load = _loadPlayer()),
                      child: const Text('Try again'),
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
        // Teachers and admins work on the website, not in the phone game.
        // The admin works on the website, not in the phone game.
        if (_isAdmin) return AdminWebsiteNotice(onSignOut: _signOut);
        final saved = snap.data;
        if (saved != null) return _lobby(saved);
        return CreatePlayerScreen(onBack: _signOut, onStart: _savePlayer);
      },
    );
  }
}

/// Thrown when the admin removed the account that is signing in.
class _AccountRemoved implements Exception {
  const _AccountRemoved();
}
