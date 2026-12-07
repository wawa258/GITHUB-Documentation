import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class SocialAuthService {
  const SocialAuthService(this._auth);

  final FirebaseAuth _auth;

  Future<UserCredential> signInWithGoogle() {
    final provider = GoogleAuthProvider()
      ..setCustomParameters({'prompt': 'select_account'});
    return signInWithProvider(provider);
  }

  Future<UserCredential> signInWithFacebook() =>
      signInWithProvider(FacebookAuthProvider());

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
