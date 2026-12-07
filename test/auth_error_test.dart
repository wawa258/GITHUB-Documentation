import 'package:codenect_project/login_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('social sign-in configuration errors give actionable messages', () {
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
    final missingCertificate = authErrorMessage(
      FirebaseAuthException(
        code: 'internal-error',
        message: 'Unable to get your package certificate hash.',
      ),
    );
    final platformCertificate = socialAuthErrorMessage(
      Exception(
        'There was an error while trying to get your package certificate hash.',
      ),
      providerName: 'Google',
    );

    expect(providerDisabled, contains('Enable it under Sign-in method'));
    expect(domainNotAllowed, contains('Add its domain'));
    expect(unsupportedPlatform, 'Open the app in Chrome.');
    expect(missingCertificate, contains('SHA-1 certificate'));
    expect(platformCertificate, contains('SHA-1 certificate'));
  });
}
