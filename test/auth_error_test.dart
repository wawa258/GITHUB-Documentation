import 'package:codenect_project/login_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Google sign-in configuration errors give actionable messages', () {
    final providerDisabled = authErrorMessage(
      FirebaseAuthException(code: 'operation-not-allowed'),
    );
    final domainNotAllowed = authErrorMessage(
      FirebaseAuthException(code: 'unauthorized-domain'),
    );
    final unsupportedPlatform = authErrorMessage(
      FirebaseAuthException(
        code: 'unsupported-platform',
        message: 'Open the app in Chrome.',
      ),
    );

    expect(providerDisabled, contains('Enable Google'));
    expect(domainNotAllowed, contains('Add its domain'));
    expect(unsupportedPlatform, 'Open the app in Chrome.');
  });
}
