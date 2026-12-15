import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
import 'package:flutter/material.dart';

import '../services/account_service.dart' show friendlyError;
import 'web_ui.dart';

/// Checks the signed-in administrator's password; throws when it is wrong.
typedef ConfirmPassword = Future<void> Function(String password);

/// Asks the administrator to type their password before something that is
/// hard to undo. True only after the password was right.
Future<bool> showPasswordDialog(
  BuildContext context, {
  required String title,
  required String text,
  required Key confirmKey,
  required String confirmLabel,
  required IconData confirmIcon,
  required ConfirmPassword confirmPassword,
  bool danger = false,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => _PasswordDialog(
        title: title,
        text: text,
        confirmKey: confirmKey,
        confirmLabel: confirmLabel,
        confirmIcon: confirmIcon,
        confirmPassword: confirmPassword,
        danger: danger,
      ),
    ) ??
    false;

class _PasswordDialog extends StatefulWidget {
  const _PasswordDialog({
    required this.title,
    required this.text,
    required this.confirmKey,
    required this.confirmLabel,
    required this.confirmIcon,
    required this.confirmPassword,
    required this.danger,
  });

  final String title;
  final String text;
  final Key confirmKey;
  final String confirmLabel;
  final IconData confirmIcon;
  final ConfirmPassword confirmPassword;
  final bool danger;

  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<_PasswordDialog> {
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    if (_busy) return;
    if (_password.text.isEmpty) {
      setState(() => _error = 'Enter your password.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.confirmPassword(_password.text);
      // Not when it was cancelled while the password was being checked.
      if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
        Navigator.of(context).pop(true);
      }
    } on Object catch (error) {
      if (!mounted) return;
      final wrong =
          error is FirebaseAuthException &&
          const {'wrong-password', 'invalid-credential'}.contains(error.code);
      setState(() {
        _busy = false;
        _error = wrong
            ? 'That password is not correct.'
            : friendlyError(error, action: 'check your password');
      });
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: WebColors.panel,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: BorderSide(color: widget.danger ? WebColors.red : WebColors.lineHi),
    ),
    title: Text(widget.title, style: webText(20, weight: FontWeight.w700)),
    content: SizedBox(
      width: 460,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.text, style: webText(14.5, color: WebColors.lav)),
          const SizedBox(height: 18),
          TextField(
            key: const ValueKey('confirm-password'),
            controller: _password,
            autofocus: true,
            obscureText: true,
            style: webText(15),
            decoration: webInput('Your password', icon: Icons.lock_outline),
            onSubmitted: (_) => _confirm(),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: webText(14, color: WebColors.red)),
          ],
        ],
      ),
    ),
    actions: [
      WebButton(
        label: 'Cancel',
        style: WebButtonStyle.quiet,
        onPressed: () => Navigator.of(context).pop(false),
      ),
      WebButton(
        key: widget.confirmKey,
        label: _busy ? 'Checking…' : widget.confirmLabel,
        icon: widget.confirmIcon,
        style: widget.danger ? WebButtonStyle.danger : WebButtonStyle.primary,
        onPressed: _busy ? null : _confirm,
      ),
    ],
  );
}
