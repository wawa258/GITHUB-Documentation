import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';

class SocialAuthService {
  const SocialAuthService(this._auth, {this.facebookLogin = _facebookSdkLogin});

  final FirebaseAuth _auth;

  /// Opens Facebook's own login; replaced in tests.
  final Future<LoginResult> Function() facebookLogin;

  static Future<LoginResult> _facebookSdkLogin() => FacebookAuth.instance.login(
    loginBehavior: LoginBehavior.nativeWithFallback,
  );

  Future<UserCredential> signInWithGoogle() {
    final provider = GoogleAuthProvider()
      ..setCustomParameters({'prompt': 'select_account'});
    return signInWithProvider(provider);
  }

  /// On Android, Firebase refuses to open Facebook's login itself ("you must
  /// use the Facebook Android SDK"), so the SDK signs the player in and
  /// Firebase only receives the result.
  Future<UserCredential> signInWithFacebook() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return signInWithProvider(FacebookAuthProvider());
    }
    return _auth.signInWithCredential(await facebookCredential());
  }

  /// Facebook's login as a Firebase credential. Throws a
  /// [FirebaseAuthException] when the player cancels or Facebook refuses.
  @visibleForTesting
  Future<OAuthCredential> facebookCredential() async {
    final LoginResult result;
    try {
      result = await facebookLogin();
    } on MissingPluginException {
      // The SDK does not start without the app's client token (strings.xml).
      throw FirebaseAuthException(code: 'facebook-not-set-up');
    }
    final token = result.accessToken?.tokenString;
    switch (result.status) {
      case LoginStatus.success when token != null:
        return FacebookAuthProvider.credential(token);
      case LoginStatus.cancelled:
        throw FirebaseAuthException(code: 'canceled');
      case LoginStatus.operationInProgress:
        throw FirebaseAuthException(code: 'facebook-login-open');
      case LoginStatus.success:
      case LoginStatus.failed:
        throw FirebaseAuthException(
          code: 'facebook-login-failed',
          message: result.message,
        );
    }
  }

  Future<UserCredential> signInWithProvider(AuthProvider provider) {
    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.windows ||
            defaultTargetPlatform == TargetPlatform.macOS)) {
      throw FirebaseAuthException(
        code: 'unsupported-platform',
        message: 'Social sign-in is not supported on this desktop platform. Open the app in Chrome, Android, or iOS.',
      );
    }

    return kIsWeb
        ? _auth.signInWithPopup(provider)
        : _auth.signInWithProvider(provider);
  }
}
