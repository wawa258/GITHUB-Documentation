import 'package:codenect_project/login_page.dart';
import 'package:codenect_project/services/progress_cloud_service.dart';
import 'package:codenect_project/services/social_account_guard.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';

class _User extends Fake implements User {
  _User(this.providers);

  final List<String> providers;
  bool deleted = false;

  @override
  String get uid => 'uid';

  @override
  List<UserInfo> get providerData => [for (final id in providers) _Info(id)];

  @override
  Future<void> delete() async => deleted = true;
}

class _Info extends Fake implements UserInfo {
  _Info(this.providerId);

  @override
  final String providerId;
}

class _Credential extends Fake implements UserCredential {
  _Credential(this.user, {required bool isNew})
    : additionalUserInfo = AdditionalUserInfo(isNewUser: isNew);

  @override
  final User user;

  @override
  final AdditionalUserInfo additionalUserInfo;
}

/// What happened to a Google / Facebook login.
typedef _Result = ({
  bool refused,
  bool signedOut,
  bool deleted,
  bool? signedUp,
});

Future<_Result> _login({
  required bool signingUp,
  required bool isNew,
  Map<String, dynamic>? profile,
  AccountStatus status = AccountStatus.player,
  List<String> providers = const ['google.com'],
  Object? loadError,
}) async {
  final user = _User(providers);
  var signedOut = false;
  bool? savedAs;
  var refused = false;
  try {
    await SocialAccountGuard(
      loadProfile: (_) async => loadError == null ? profile : throw loadError,
      status: (_) async => status,
      saveProfile: (_, {required signedUp}) async => savedAs = signedUp,
      signOut: () async => signedOut = true,
    ).admit(_Credential(user, isNew: isNew), signingUp: signingUp);
  } on NoCodenectAccount {
    refused = true;
  }
  return (
    refused: refused,
    signedOut: signedOut,
    deleted: user.deleted,
    signedUp: savedAs,
  );
}

void main() {
  test('signing in without an account is refused and leaves nothing', () async {
    final result = await _login(signingUp: false, isNew: true);
    expect(result.refused, isTrue);
    expect(result.signedOut, isTrue);
    expect(result.deleted, isTrue);
    expect(result.signedUp, isNull, reason: 'no profile is saved');
  });

  test('a login left by an old sign-in is refused, but not deleted', () async {
    final result = await _login(
      signingUp: false,
      isNew: false,
      profile: {'email': 'a@b.c', 'lastLoginAt': 1},
    );
    expect(result.refused, isTrue);
    expect(result.signedOut, isTrue);
    expect(result.deleted, isFalse);
  });

  test('creating an account works, and signing in works after it', () async {
    final created = await _login(signingUp: true, isNew: true);
    expect(created.refused, isFalse);
    expect(created.signedOut, isFalse);
    expect(created.signedUp, isTrue);

    final signedIn = await _login(
      signingUp: false,
      isNew: false,
      profile: {'signedUpAt': 1},
    );
    expect(signedIn.refused, isFalse);
    expect(signedIn.signedOut, isFalse);
    expect(signedIn.signedUp, isFalse);
  });

  test('players who already have a character keep signing in', () async {
    final result = await _login(
      signingUp: false,
      isNew: false,
      profile: {
        'player': {'name': 'Ana'},
      },
    );
    expect(result.refused, isFalse);
    expect(result.signedOut, isFalse);
  });

  test('an email account linked to Google can sign in', () async {
    final result = await _login(
      signingUp: false,
      isNew: false,
      profile: {'email': 'a@b.c'},
      providers: ['password', 'google.com'],
    );
    expect(result.refused, isFalse);
  });

  test('admins and removed players go on to their own screens', () async {
    for (final status in [AccountStatus.admin, AccountStatus.removed]) {
      for (final signingUp in [true, false]) {
        final result = await _login(
          signingUp: signingUp,
          isNew: false,
          status: status,
        );
        expect(result.refused, isFalse, reason: '$status');
        expect(result.signedOut, isFalse, reason: '$status');
        expect(result.signedUp, isNull, reason: '$status: nothing is saved');
      }
    }
  });

  test('when the account cannot be checked, nobody gets in', () async {
    await expectLater(
      _login(signingUp: false, isNew: false, loadError: Exception('offline')),
      throwsException,
    );
  });

  test('the message says to create an account first', () {
    expect(noAccountMessage('Google'), contains('Create one here first'));
    expect(noAccountMessage('Facebook'), contains('Facebook'));
  });
}
