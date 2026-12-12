import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'progress_cloud_service.dart';

/// Someone pressed Google or Facebook on the sign-in page without having
/// created a Codenect account first.
class NoCodenectAccount implements Exception {
  const NoCodenectAccount();

  @override
  String toString() => 'NoCodenectAccount';
}

/// Decides whether a Google / Facebook login may enter the game.
///
/// Firebase makes a login for anyone who picks a Google or Facebook account,
/// so "signed in" does not mean "has a Codenect account". Only the create
/// account page may start a new one.
class SocialAccountGuard {
  const SocialAccountGuard({
    required this.loadProfile,
    required this.status,
    required this.saveProfile,
    required this.signOut,
  });

  /// The player's `users/{uid}` document; null when there is none.
  final Future<Map<String, dynamic>?> Function(User user) loadProfile;
  final Future<AccountStatus> Function(User user) status;

  /// Saves the sign-in to the profile. `signedUp` marks a created account.
  final Future<void> Function(User user, {required bool signedUp}) saveProfile;
  final Future<void> Function() signOut;

  /// Whether [profile] belongs to an account the player created: it has a
  /// character, or the player went through the create account page. A profile
  /// without either was left by an old sign-in that never created one.
  static bool isCreated(Map<String, dynamic>? profile) =>
      profile != null &&
      (profile['player'] != null || profile['signedUpAt'] != null);

  /// Lets [credential] in, or signs it out again and throws
  /// [NoCodenectAccount]. Any other failure also signs out, so nobody gets
  /// in without being checked.
  Future<void> admit(
    UserCredential credential, {
    required bool signingUp,
  }) async {
    final user = credential.user;
    if (user == null) return;
    final isNew = credential.additionalUserInfo?.isNewUser ?? false;
    try {
      if (isNew) {
        if (!signingUp) throw const NoCodenectAccount();
      } else if (!isCreated(await loadProfile(user))) {
        // Admins have no character, and players removed by the admin get
        // their own message after signing in.
        if (await status(user) != AccountStatus.player) return;
        final emailAccount = user.providerData.any(
          (provider) => provider.providerId == 'password',
        );
        if (!signingUp && !emailAccount) throw const NoCodenectAccount();
      }
      await saveProfile(user, signedUp: signingUp);
    } on Object {
      // A login made just now, without an account, leaves nothing behind.
      if (isNew && !signingUp) {
        try {
          await user.delete();
        } on Object catch (error) {
          debugPrint('Could not remove the unused login: $error');
        }
      }
      await signOut();
      rethrow;
    }
  }
}
