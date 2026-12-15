import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../create_player_screen.dart' show px;
import '../services/account_service.dart' show friendlyError;
import '../services/admin_repository.dart';
import '../ui/animated_codenect_background.dart';
import '../ui/pixel_wordmark.dart';
import 'admin_panel.dart';
import 'idle_sign_out.dart';
import 'web_ui.dart';

/// A signed-in website user.
class WebUser {
  const WebUser({required this.uid, required this.email});

  final String uid;
  final String email;
}

/// Sign-in and data used by the admin website; faked in tests.
abstract interface class AdminWebBackend {
  Stream<WebUser?> userChanges();
  Future<void> signIn(String email, String password);
  Future<void> sendPasswordReset(String email);
  Future<void> signOut();

  /// Signs the current admin in again with [password]; throws when wrong.
  Future<void> confirmPassword(String password);

  /// Whether [user] is the Codenect administrator.
  Future<bool> isAdmin(WebUser user);
  AdminRepository get admin;
}

class FirebaseAdminWebBackend implements AdminWebBackend {
  FirebaseAdminWebBackend({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  @override
  late final AdminRepository admin = FirestoreAdminRepository(
    firestore: _db,
    currentAdmin: () {
      final user = _auth.currentUser;
      return (uid: user?.uid ?? '', email: user?.email ?? '');
    },
  );

  @override
  Stream<WebUser?> userChanges() => _auth.authStateChanges().map(
    (user) =>
        user == null ? null : WebUser(uid: user.uid, email: user.email ?? ''),
  );

  @override
  Future<void> signIn(String email, String password) async {
    // The sign-in ends when the browser tab is closed.
    if (kIsWeb) await _auth.setPersistence(Persistence.SESSION);
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  @override
  Future<void> confirmPassword(String password) async {
    final user = _auth.currentUser;
    final email = user?.email;
    if (user == null || email == null) {
      throw FirebaseAuthException(code: 'requires-recent-login');
    }
    await user.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: email, password: password),
    );
    // The Firestore rules read the new sign-in time from a fresh token.
    await user.getIdToken(true);
  }

  @override
  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  Future<bool> isAdmin(WebUser user) async =>
      (await _db.collection('admins').doc(user.uid).get()).exists;
}

/// The Codenect admin website.
class AdminWebApp extends StatelessWidget {
  const AdminWebApp({super.key, required this.backend});

  final AdminWebBackend backend;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Codenect Admin',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: WebColors.gold,
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: WebColors.page,
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: WebColors.row,
        contentTextStyle: webText(14),
        width: 460,
      ),
    ),
    home: AdminWebGate(backend: backend),
  );
}

/// Shows the sign-in page, or the admin panel for the admin account.
class AdminWebGate extends StatefulWidget {
  const AdminWebGate({super.key, required this.backend});

  final AdminWebBackend backend;

  @override
  State<AdminWebGate> createState() => _AdminWebGateState();
}

class _AdminWebGateState extends State<AdminWebGate> {
  StreamSubscription<WebUser?>? _sub;
  WebUser? _user;
  bool _authKnown = false;

  /// Shown on the sign-in page after an idle sign-out.
  String? _notice;
  Future<bool>? _admin;

  @override
  void initState() {
    super.initState();
    _sub = widget.backend.userChanges().listen((user) {
      if (!mounted) return;
      setState(() {
        _authKnown = true;
        _user = user;
        if (user != null) _notice = null;
        _admin = user == null ? null : widget.backend.isAdmin(user);
      });
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _idle() async {
    // Close any open dialog too: it may show a student's details.
    Navigator.of(context).popUntil((route) => route.isFirst);
    setState(
      () => _notice =
          'You were signed out after ${adminIdleLimit.inMinutes} minutes '
          'without activity.',
    );
    await widget.backend.signOut();
  }

  void _retry() {
    final user = _user;
    if (user == null) return;
    setState(() {
      _admin = widget.backend.isAdmin(user);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_authKnown) return const _Loading();
    final user = _user;
    if (user == null) {
      return AdminSignInPage(backend: widget.backend, notice: _notice);
    }
    return FutureBuilder<bool>(
      future: _admin,
      builder: (context, snap) {
        if (snap.hasError) {
          return _MessagePage(
            icon: Icons.error_outline,
            title: 'Could not open the admin panel',
            text: friendlyError(snap.error!, action: 'open the admin panel'),
            actions: [
              WebButton(
                label: 'Try again',
                style: WebButtonStyle.primary,
                onPressed: _retry,
              ),
              WebButton(label: 'Log out', onPressed: widget.backend.signOut),
            ],
          );
        }
        final isAdmin = snap.data;
        if (isAdmin == null) return const _Loading();
        if (!isAdmin) {
          return _MessagePage(
            icon: Icons.lock_outline,
            title: 'Admin only',
            text:
                'This website is for the Codenect admin. Players use the '
                'Codenect phone app.',
            actions: [
              WebButton(
                key: const ValueKey('web-not-admin-logout'),
                label: 'Log out',
                icon: Icons.logout,
                style: WebButtonStyle.primary,
                onPressed: widget.backend.signOut,
              ),
            ],
          );
        }
        return IdleSignOut(
          limit: adminIdleLimit,
          onIdle: _idle,
          child: AdminPanel(
            adminEmail: user.email,
            repository: widget.backend.admin,
            onSignOut: widget.backend.signOut,
            confirmPassword: widget.backend.confirmPassword,
          ),
        );
      },
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => const Scaffold(
    backgroundColor: WebColors.page,
    body: Center(child: CircularProgressIndicator(color: WebColors.gold)),
  );
}

/// The split desktop page: the animated game background with the website's
/// name on the left, and a form on the right. On narrow screens only the
/// form is shown.
class _SplitPage extends StatelessWidget {
  const _SplitPage({required this.child});

  final Widget child;

  static const _features = [
    (Icons.insights_outlined, "See every student's level, points and tasks"),
    (Icons.edit_outlined, "Edit a student's details or remove an account"),
    (Icons.history, 'Review sign-ins, score changes and reports'),
    (Icons.backup_outlined, 'Back up and restore all player data'),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: WebColors.page,
    body: LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= webCompactWidth;
        final form = Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: child,
            ),
          ),
        );
        if (!wide) {
          return Stack(
            children: [
              const Positioned.fill(child: AnimatedCodenectBackground()),
              const Positioned.fill(
                child: ColoredBox(color: Color(0xB3130A2E)),
              ),
              form,
            ],
          );
        }
        return Row(
          children: [
            Expanded(
              flex: 6,
              child: Stack(
                children: [
                  const Positioned.fill(child: AnimatedCodenectBackground()),
                  const Positioned.fill(
                    child: ColoredBox(color: Color(0x66130A2E)),
                  ),
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.all(56),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          PixelWordmark(size: 44),
                          const SizedBox(height: 18),
                          Text('ADMIN PANEL', style: px(12, WebColors.gold)),
                          const SizedBox(height: 26),
                          Text(
                            'Follow every player through the game.',
                            style: webText(34, weight: FontWeight.w700),
                          ),
                          const SizedBox(height: 26),
                          for (final (icon, text) in _features)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: const Color(0x33FFC933),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      icon,
                                      color: WebColors.gold,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Text(
                                      text,
                                      style: webText(17, color: WebColors.lav),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 560,
              decoration: const BoxDecoration(
                color: WebColors.sidebar,
                border: Border(left: BorderSide(color: WebColors.line)),
              ),
              child: form,
            ),
          ],
        );
      },
    ),
  );
}

class _MessagePage extends StatelessWidget {
  const _MessagePage({
    required this.icon,
    required this.title,
    required this.text,
    required this.actions,
  });

  final IconData icon;
  final String title;
  final String text;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => _SplitPage(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: const Color(0x33FFC933),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(icon, color: WebColors.gold, size: 34),
        ),
        const SizedBox(height: 22),
        Text(title, style: webText(30, weight: FontWeight.w700)),
        const SizedBox(height: 10),
        Text(text, style: webText(16, color: WebColors.lav)),
        const SizedBox(height: 28),
        Wrap(spacing: 10, runSpacing: 10, children: actions),
      ],
    ),
  );
}

/// The admin's email and password sign-in.
class AdminSignInPage extends StatefulWidget {
  const AdminSignInPage({super.key, required this.backend, this.notice});

  final AdminWebBackend backend;

  /// Why the admin sees this page again, if there is a reason.
  final String? notice;

  @override
  State<AdminSignInPage> createState() => _AdminSignInPageState();
}

class _AdminSignInPageState extends State<AdminSignInPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _showPassword = false;
  String? _error;
  late String? _info = widget.notice;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action, String what) async {
    setState(() {
      _busy = true;
      _error = null;
      _info = null;
    });
    try {
      await action();
    } on Object catch (error) {
      if (mounted) setState(() => _error = friendlyError(error, action: what));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _submit() {
    final email = _email.text.trim();
    if (!email.contains('@') || !email.contains('.')) {
      setState(() => _error = 'Enter a valid email address.');
      return;
    }
    if (_password.text.isEmpty) {
      setState(() => _error = 'Enter your password.');
      return;
    }
    _run(() => widget.backend.signIn(email, _password.text), 'sign in');
  }

  Future<void> _forgot() async {
    final email = _email.text.trim();
    if (!email.contains('@')) {
      setState(() => _error = 'Type your email first, then tap Forgot.');
      return;
    }
    await _run(() => widget.backend.sendPasswordReset(email), 'send the email');
    if (mounted && _error == null) {
      setState(() => _info = 'Password reset email sent to $email.');
    }
  }

  @override
  Widget build(BuildContext context) => _SplitPage(
    child: AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Admin sign in', style: webText(32, weight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(
            'Sign in with the Codenect admin account.',
            style: webText(15.5, color: WebColors.lav),
          ),
          const SizedBox(height: 28),
          TextField(
            key: const ValueKey('web-email'),
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            style: webText(15.5),
            decoration: webInput('Email', icon: Icons.mail_outline),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 14),
          TextField(
            key: const ValueKey('web-password'),
            controller: _password,
            obscureText: !_showPassword,
            autofillHints: const [AutofillHints.password],
            style: webText(15.5),
            decoration: webInput('Password', icon: Icons.lock_outline).copyWith(
              suffixIcon: IconButton(
                tooltip: _showPassword ? 'Hide password' : 'Show password',
                onPressed: () => setState(() => _showPassword = !_showPassword),
                icon: Icon(
                  _showPassword ? Icons.visibility_off : Icons.visibility,
                  color: WebColors.muted,
                ),
              ),
            ),
            onSubmitted: (_) => _submit(),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _busy ? null : _forgot,
              child: Text(
                'Forgot password?',
                style: webText(14, color: WebColors.lav),
              ),
            ),
          ),
          if (_error != null)
            _Notice(text: _error!, color: WebColors.red, icon: Icons.error),
          if (_info != null)
            _Notice(
              text: _info!,
              color: WebColors.green,
              icon: Icons.check_circle,
            ),
          SizedBox(
            height: 52,
            child: WebButton(
              key: const ValueKey('web-submit'),
              label: _busy ? 'Please wait…' : 'Sign in',
              style: WebButtonStyle.primary,
              onPressed: _busy ? null : _submit,
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'Players don\'t sign in here. They play in the Codenect phone app.',
            style: webText(13.5, color: WebColors.muted),
          ),
        ],
      ),
    ),
  );
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text, required this.color, required this.icon});

  final String text;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 14),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .12),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: color.withValues(alpha: .5)),
    ),
    child: Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text, style: webText(14, color: color)),
        ),
      ],
    ),
  );
}
