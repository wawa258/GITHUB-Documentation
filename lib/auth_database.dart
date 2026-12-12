import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:codenect_project/services/progress_cloud_service.dart';
import 'package:codenect_project/services/social_account_guard.dart';
import 'package:codenect_project/services/social_auth_service.dart';
import 'package:flutter/foundation.dart';

class AuthDatabase {
  AuthDatabase({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  static final AuthDatabase instance = AuthDatabase();

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserCredential> createAccount({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user;
    if (user != null) await _saveUserProfile(user, signedUp: true);
    return credential;
  }

  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user;
    if (user != null) await _saveUserProfile(user);
    return credential;
  }

  /// True while a Google / Facebook login is being checked. The app stays on
  /// the sign-in page until it is false, whatever Firebase says.
  final ValueNotifier<bool> checkingAccount = ValueNotifier(false);

  User? get currentUser => _auth.currentUser;

  /// [signingUp] is true on the create account page. On the sign-in page a
  /// login without a Codenect account is refused with [NoCodenectAccount].
  Future<UserCredential> signInWithGoogle({required bool signingUp}) =>
      _socialSignIn(SocialAuthService(_auth).signInWithGoogle, signingUp);

  Future<UserCredential> signInWithFacebook({required bool signingUp}) =>
      _socialSignIn(SocialAuthService(_auth).signInWithFacebook, signingUp);

  Future<UserCredential> _socialSignIn(
    Future<UserCredential> Function() signIn,
    bool signingUp,
  ) async {
    checkingAccount.value = true;
    try {
      final credential = await signIn();
      await SocialAccountGuard(
        loadProfile: (user) async =>
            (await _firestore
                    .collection('users')
                    .doc(user.uid)
                    .get(const GetOptions(source: Source.server)))
                .data(),
        status: (user) =>
            FirestoreProgressCloud(firestore: _firestore).status(user.uid),
        saveProfile: (user, {required signedUp}) =>
            _saveUserProfile(user, signedUp: signedUp),
        signOut: _auth.signOut,
      ).admit(credential, signingUp: signingUp);
      return credential;
    } finally {
      checkingAccount.value = false;
    }
  }

  Future<void> sendPasswordResetEmail(String email) {
    return _auth.sendPasswordResetEmail(email: email);
  }

  Future<String> verifyPasswordResetCode(String code) {
    return _auth.verifyPasswordResetCode(code);
  }

  Future<void> confirmPasswordReset({
    required String code,
    required String newPassword,
  }) {
    return _auth.confirmPasswordReset(code: code, newPassword: newPassword);
  }

  Future<void> signOut() => _auth.signOut();

  Future<void> _saveUserProfile(User user, {bool signedUp = false}) async {
    final profileRef = _firestore.collection('users').doc(user.uid);
    final existingProfile = await profileRef.get();
    final profile = <String, Object>{
      'providerIds': user.providerData
          .map((provider) => provider.providerId)
          .toList(),
      'lastLoginAt': FieldValue.serverTimestamp(),
    };

    final email = user.email;
    if (email != null) profile['email'] = email;
    if (!existingProfile.exists) {
      profile['createdAt'] = FieldValue.serverTimestamp();
    }
    // Set once, when the account is created on purpose: see
    // [SocialAccountGuard.isCreated].
    if (signedUp && existingProfile.data()?['signedUpAt'] == null) {
      profile['signedUpAt'] = FieldValue.serverTimestamp();
    }

    await profileRef.set(profile, SetOptions(merge: true));
  }
}
