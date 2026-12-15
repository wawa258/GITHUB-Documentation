import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../create_player_screen.dart' show PlayerConfig;
import 'offline_game_progress_store.dart';

/// Kinds of events kept in a player's activity history.
abstract final class ActivityType {
  static const accountCreated = 'account_created';
  static const signIn = 'sign_in';
  static const signOut = 'sign_out';
  static const profileUpdated = 'profile_updated';
  static const passwordReset = 'password_reset';
  static const emailVerification = 'email_verification';
  static const reportSent = 'report_sent';
  static const progressSynced = 'progress_synced';
  static const tasksCompleted = 'tasks_completed';
  static const scoreChanged = 'score_changed';
  static const levelComplete = 'level_complete';
  static const levelUnlocked = 'level_unlocked';
  static const rankUp = 'rank_up';
  static const lookChanged = 'look_changed';
}

/// Categories a player can pick when reporting a problem.
const reportCategories = [
  'Bug or crash',
  'Security concern',
  'Someone used my account',
  'Other',
];

/// Account features of the player's profile: activity history, profile
/// changes, password reset, problem reports and deleting the account.
class AccountService {
  AccountService({
    OfflineGameProgressStore? store,
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  }) : _store = store ?? OfflineGameProgressStore.instance,
       _firestoreOverride = firestore,
       _authOverride = auth;

  static final AccountService instance = AccountService();

  final OfflineGameProgressStore _store;
  final FirebaseFirestore? _firestoreOverride;
  final FirebaseAuth? _authOverride;

  FirebaseFirestore get _firestore =>
      _firestoreOverride ?? FirebaseFirestore.instance;
  FirebaseAuth get _auth => _authOverride ?? FirebaseAuth.instance;

  OfflineGameProgressStore get store => _store;

  /// Records an important event: on the phone (activity history and
  /// notifications) and, when online, in Firestore so it can be reviewed.
  Future<void> logActivity(
    String userId, {
    required String type,
    required String title,
    String detail = '',
  }) async {
    try {
      await _store.addActivity(
        userId,
        type: type,
        title: title,
        detail: detail,
      );
    } on Object catch (error) {
      debugPrint('Could not save activity locally: $error');
    }
    // Firestore queues the write while offline; nothing waits for it.
    unawaited(
      _firestore
          .collection('users')
          .doc(userId)
          .collection('activity')
          .add({
            'type': type,
            'title': title,
            'detail': detail,
            'platform': defaultTargetPlatform.name,
            'createdAt': FieldValue.serverTimestamp(),
          })
          .then<void>((_) {})
          .catchError((Object error) {
            debugPrint('Could not save activity online: $error');
          }),
    );
  }

  /// Saves edited profile details. Returns an error message, or null.
  Future<String?> updateProfile(
    String userId,
    PlayerConfig player, {
    String type = ActivityType.profileUpdated,
    String detail = 'Your name, full name or section was changed.',
  }) async {
    final problem = validateProfile(
      name: player.name,
      fullName: player.fullName,
      section: player.section,
    );
    if (problem != null) return problem;
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .set({
            'player': player.toJson(),
            'playerName': player.name,
          }, SetOptions(merge: true))
          .timeout(const Duration(seconds: 12));
      await _store.rememberAccount(userId, player: player.toJson());
      await logActivity(
        userId,
        type: type,
        title: type == ActivityType.lookChanged
            ? 'New look saved'
            : 'Profile updated',
        detail: detail,
      );
      return null;
    } on Object catch (error) {
      return friendlyError(error, action: 'save your profile');
    }
  }

  /// Sends a password reset email to the signed-in player.
  Future<String> sendPasswordReset(String userId, String? email) async {
    if (email == null || email.isEmpty) {
      return 'This account signs in with Google or Facebook, so its password '
          'is managed there.';
    }
    try {
      await _auth.sendPasswordResetEmail(email: email);
      await logActivity(
        userId,
        type: ActivityType.passwordReset,
        title: 'Password reset requested',
        detail: 'A link to change your password was sent to your email.',
      );
      return 'We sent a link to change your password to ${maskEmail(email)}.';
    } on Object catch (error) {
      return friendlyError(error, action: 'send the password email');
    }
  }

  /// Sends the "verify your email" message again.
  Future<String> sendEmailVerification(String userId) async {
    final user = _auth.currentUser;
    if (user == null) return 'Sign in again, then try once more.';
    try {
      await user.sendEmailVerification();
      await logActivity(
        userId,
        type: ActivityType.emailVerification,
        title: 'Verification email sent',
      );
      return 'Check your inbox for the verification link.';
    } on Object catch (error) {
      return friendlyError(error, action: 'send the verification email');
    }
  }

  /// Sends a problem or security report. Returns an error message, or null.
  Future<String?> sendReport({
    required String userId,
    required String? email,
    required String category,
    required String message,
  }) async {
    final text = message.trim();
    if (!reportCategories.contains(category)) return 'Choose a category.';
    if (text.length < 10) {
      return 'Please describe the problem (at least 10 characters).';
    }
    if (text.length > 1000) return 'Please keep it under 1000 characters.';
    try {
      await _firestore
          .collection('reports')
          .add({
            'userId': userId,
            'email': ?email,
            'category': category,
            'message': text,
            'platform': defaultTargetPlatform.name,
            'status': 'new',
            'createdAt': FieldValue.serverTimestamp(),
          })
          .timeout(const Duration(seconds: 12));
      await logActivity(
        userId,
        type: ActivityType.reportSent,
        title: 'Report sent',
        detail: category,
      );
      return null;
    } on Object catch (error) {
      return friendlyError(error, action: 'send your report');
    }
  }

  /// Deletes the player's account and all their data, online and on this
  /// phone. Returns an error message, or null when it is gone.
  Future<String?> deleteAccount(String userId) async {
    final user = _auth.currentUser;
    if (user == null || user.uid != userId) {
      return 'Sign in again, then try once more.';
    }
    // Firebase only deletes accounts that signed in a moment ago.
    final lastSignIn = user.metadata.lastSignInTime;
    if (lastSignIn == null ||
        DateTime.now().difference(lastSignIn) > const Duration(minutes: 4)) {
      return 'For your safety, sign out and sign in again, then delete the '
          'account within a few minutes.';
    }
    try {
      final userDoc = _firestore.collection('users').doc(userId);
      final activity = await userDoc.collection('activity').get();
      // The profile goes in the first batch: the rules only let a player
      // delete activity together with the whole account.
      final docs = [
        userDoc,
        userDoc.collection('gameProgress').doc('current'),
        userDoc.collection('gameSave').doc('current'),
        // Ranks: a deleted player must not stay on the leaderboard.
        _firestore.collection('leaderboard').doc(userId),
        for (final doc in activity.docs) doc.reference,
      ];
      for (var i = 0; i < docs.length; i += 400) {
        final batch = _firestore.batch();
        for (final doc in docs.skip(i).take(400)) {
          batch.delete(doc);
        }
        await batch.commit();
      }
      await _store.deleteUserData(userId);
      await user.delete();
      return null;
    } on Object catch (error) {
      return friendlyError(error, action: 'delete your account');
    }
  }
}

/// Checks profile details before they are saved. Returns a message, or null.
String? validateProfile({
  required String name,
  required String fullName,
  required String section,
}) {
  final trimmedName = name.trim();
  if (trimmedName.isEmpty) return 'Enter a character name.';
  if (trimmedName.length > 20) {
    return 'Keep the character name under 20 characters.';
  }
  final trimmedFull = fullName.trim();
  if (trimmedFull.isEmpty) return 'Enter your full name.';
  if (trimmedFull.length > 60) {
    return 'Keep your full name under 60 characters.';
  }
  if (!RegExp(r"^[A-Za-zÀ-ÿñÑ .'-]+$").hasMatch(trimmedFull)) {
    return 'Use letters only in your full name.';
  }
  if (section.trim().length > 40) {
    return 'Keep the section under 40 characters.';
  }
  return null;
}

/// "juan.delacruz@gmail.com" -> "ju***@gmail.com", so a screen never shows
/// the whole address.
String maskEmail(String email) {
  final at = email.indexOf('@');
  if (at <= 0) return email;
  final name = email.substring(0, at);
  final shown = name.length <= 2 ? name.substring(0, 1) : name.substring(0, 2);
  return '$shown***${email.substring(at)}';
}

/// A clear message for the player, without codes, stack traces or private
/// details. The technical error goes to the debug log only.
String friendlyError(Object error, {required String action}) {
  debugPrint('Could not $action: $error');
  if (error is TimeoutException) {
    return 'Could not $action. Check your internet connection and try again.';
  }
  final code = switch (error) {
    FirebaseAuthException(:final code) => code,
    FirebaseException(:final code) => code,
    _ => '',
  };
  return switch (code) {
    'network-request-failed' || 'unavailable' =>
      'Could not $action. Check your internet connection and try again.',
    'requires-recent-login' =>
      'For your safety, sign out and sign in again, then try once more.',
    'permission-denied' => 'You are not allowed to do that.',
    'too-many-requests' => 'Too many tries. Please wait a moment.',
    'user-not-found' || 'invalid-email' => 'That email is not registered.',
    _ => 'Could not $action. Please try again.',
  };
}
