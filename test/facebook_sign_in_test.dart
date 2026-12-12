import 'package:codenect_project/login_page.dart';
import 'package:codenect_project/services/social_auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAuth extends Fake implements FirebaseAuth {
  AuthCredential? received;

  @override
  Future<UserCredential> signInWithCredential(AuthCredential credential) async {
    received = credential;
    return _FakeCredential();
  }

  @override
  Future<UserCredential> signInWithProvider(AuthProvider provider) =>
      throw StateError('Firebase cannot open the Facebook login on Android');
}

class _FakeCredential extends Fake implements UserCredential {}

LoginResult _success() => LoginResult(
  status: LoginStatus.success,
  accessToken: ClassicToken(
    declinedPermissions: const [],
    grantedPermissions: const ['email'],
    userId: '1',
    expires: DateTime(2030),
    tokenString: 'fb-token',
    applicationId: '2',
  ),
);

Future<String> _codeFor(Future<LoginResult> Function() login) async {
  final auth = _FakeAuth();
  try {
    await SocialAuthService(auth, facebookLogin: login).signInWithFacebook();
  } on FirebaseAuthException catch (error) {
    expect(auth.received, isNull);
    return error.code;
  }
  return 'signed in';
}

void main() {
  // Tests run as Android unless told otherwise.
  test(
    'Facebook signs in with its SDK and hands the token to Firebase',
    () async {
      final auth = _FakeAuth();
      await SocialAuthService(
        auth,
        facebookLogin: () async => _success(),
      ).signInWithFacebook();

      expect(auth.received?.providerId, 'facebook.com');
      expect((auth.received! as OAuthCredential).accessToken, 'fb-token');
    },
  );

  test('a login that does not finish never reaches Firebase', () async {
    expect(
      await _codeFor(() async => LoginResult(status: LoginStatus.cancelled)),
      'canceled',
    );
    expect(
      await _codeFor(
        () async => LoginResult(status: LoginStatus.failed, message: 'no'),
      ),
      'facebook-login-failed',
    );
    expect(
      await _codeFor(
        () async => LoginResult(status: LoginStatus.operationInProgress),
      ),
      'facebook-login-open',
    );
    expect(
      await _codeFor(() async => throw MissingPluginException()),
      'facebook-not-set-up',
    );
  });

  test('a refused Facebook login does not talk about a wrong password', () {
    final message = socialAuthErrorMessage(
      FirebaseAuthException(code: 'invalid-credential'),
      providerName: 'Facebook',
    );
    expect(message, contains('Facebook sign-in was refused'));
    expect(message, isNot(contains('password')));
  });
}
