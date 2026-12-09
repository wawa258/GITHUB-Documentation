import 'dart:async';

import 'package:flame/game.dart';
import 'package:codenect_project/create_player_screen.dart';
import 'package:codenect_project/login_page.dart';
import 'package:codenect_project/room_game.dart';
import 'package:codenect_project/screens/game_loading_screen.dart';
import 'package:codenect_project/screens/lobby_screen.dart';
import 'package:codenect_project/screens/lobby_section_page.dart';
import 'package:codenect_project/services/game_progress_service.dart';
import 'package:codenect_project/sign_up_page.dart';
import 'package:codenect_project/ui/press_enter_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart' as ffi;

Widget authAppWithRoutes() => MaterialApp(
  home: const LoginPage(),
  routes: {SignUpPage.routeName: (_) => const SignUpPage()},
);

void setViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> pumpBackgroundFrame(WidgetTester tester) =>
    tester.pump(const Duration(milliseconds: 400));

class _MemoryProgressStore implements GameProgressStore {
  _MemoryProgressStore(this.progress);

  GameProgress progress;
  String? loadedUserId;
  String? savedUserId;
  int saveCount = 0;

  @override
  Future<GameProgress> load(String userId) async {
    loadedUserId = userId;
    return progress;
  }

  @override
  Future<GameProgress> completeQuest(String userId, int questId) async {
    savedUserId = userId;
    final updatedProgress = progress.completeQuest(questId);
    if (!identical(updatedProgress, progress)) {
      progress = updatedProgress;
      saveCount++;
    }
    return progress;
  }
}

void main() {
  setUpAll(() {
    ffi.sqfliteFfiInit();
    sqflite.databaseFactory = ffi.databaseFactoryFfi;
  });

  testWidgets('loading screen bar follows the real loading steps', (
    tester,
  ) async {
    setViewport(tester, const Size(1280, 720));
    var loadingComplete = false;
    final firstStep = Completer<void>();
    final secondStep = Completer<void>();
    await tester.pumpWidget(
      MaterialApp(
        home: GameLoadingScreen(
          steps: [
            LoadingStep('STARTING SERVICES', (_, _) => firstStep.future),
            LoadingStep('LOADING ARTWORK', (_, _) => secondStep.future),
          ],
          onComplete: () => loadingComplete = true,
        ),
      ),
    );
    await tester.pump();

    expect(find.text('LOADING'), findsOneWidget);
    expect(find.text('STARTING SERVICES'), findsOneWidget);
    expect(find.bySemanticsLabel('Codenect logo'), findsOneWidget);
    final background = find.byKey(
      const ValueKey('codenect-animated-background'),
    );
    expect(background, findsOneWidget);
    final cloud = find.byKey(const ValueKey('codenect-cloud-A'));
    expect(cloud, findsOneWidget);
    final initialCloudLeft = tester.getTopLeft(cloud).dx;
    final fireflies = find.byKey(const ValueKey('codenect-fireflies'));
    final initialFireflyPainter = tester.widget<CustomPaint>(fireflies).painter;
    expect(find.byKey(const ValueKey('pixel-loading-meter')), findsOneWidget);
    final progress = find.byKey(const ValueKey('loading-progress-semantics'));
    final percentage = find.byKey(const ValueKey('visible-loading-percentage'));
    expect(tester.getSemantics(progress).value, '0%');
    expect(tester.widget<Text>(percentage).data, '0%');

    // Nothing finished yet: the bar waits however long it takes.
    await tester.pump(const Duration(seconds: 3));
    expect(tester.getSemantics(progress).value, '0%');
    expect(tester.getTopLeft(cloud).dx, greaterThan(initialCloudLeft));
    expect(
      tester.widget<CustomPaint>(fireflies).painter,
      isNot(same(initialFireflyPainter)),
    );

    firstStep.complete();
    await tester.pump();
    expect(find.text('LOADING ARTWORK'), findsOneWidget);
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(tester.getSemantics(progress).value, '50%');
    expect(tester.widget<Text>(percentage).data, '50%');
    expect(loadingComplete, isFalse);

    secondStep.complete();
    await tester.pump();
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(tester.getSemantics(progress).value, '100%');
    expect(loadingComplete, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a failed loading step can be retried', (tester) async {
    setViewport(tester, const Size(1280, 720));
    var attempts = 0;
    var loadingComplete = false;
    await tester.pumpWidget(
      MaterialApp(
        home: GameLoadingScreen(
          minimumDisplayDuration: Duration.zero,
          steps: [
            LoadingStep('STARTING SERVICES', (_, _) async {
              attempts++;
              if (attempts == 1) throw StateError('offline');
            }),
          ],
          onComplete: () => loadingComplete = true,
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.text('COULD NOT START'), findsOneWidget);

    await tester.tap(find.text('TRY AGAIN'));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(attempts, 2);
    expect(find.text('COULD NOT START'), findsNothing);
    expect(loadingComplete, isTrue);
  });

  testWidgets('enter screen blinks and accepts keyboard or tap input', (
    tester,
  ) async {
    setViewport(tester, const Size(1280, 720));
    var started = false;
    await tester.pumpWidget(
      MaterialApp(home: PressEnterScreen(onEnter: () => started = true)),
    );
    await tester.pump();

    final animation = find.byKey(const ValueKey('enter-prompt-animation'));
    final startOpacity = tester.widget<FadeTransition>(animation).opacity.value;
    await tester.pump(const Duration(milliseconds: 450));
    final pulsedOpacity = tester
        .widget<FadeTransition>(animation)
        .opacity
        .value;
    expect(pulsedOpacity, greaterThan(startOpacity));
    expect(find.text('Enter'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('codenect-animated-background')),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('Press Enter to start Codenect'),
      findsOneWidget,
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(started, isTrue);
    started = false;
    await tester.tapAt(const Offset(640, 350));
    expect(started, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('login screen provides sign-in options and fields', (
    tester,
  ) async {
    setViewport(tester, const Size(844, 390));
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));
    await pumpBackgroundFrame(tester);

    expect(
      find.byKey(const ValueKey('codenect-animated-background')),
      findsOneWidget,
    );
    expect(find.text('Google'), findsOneWidget);
    expect(find.text('Facebook'), findsOneWidget);
    expect(find.text('PRESS START'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('login email and password fields stay the same height', (
    tester,
  ) async {
    setViewport(tester, const Size(844, 390));
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));
    await pumpBackgroundFrame(tester);

    final emailRect = tester.getRect(find.byKey(const ValueKey('login-email')));
    final passwordRect = tester.getRect(
      find.byKey(const ValueKey('login-password')),
    );
    expect(
      (emailRect.height - passwordRect.height).abs(),
      lessThanOrEqualTo(1),
    );

    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    final visiblePasswordRect = tester.getRect(
      find.byKey(const ValueKey('login-password')),
    );
    expect(visiblePasswordRect.height, emailRect.height);
    expect(tester.takeException(), isNull);
  });

  testWidgets('landscape login stays usable with the keyboard open', (
    tester,
  ) async {
    setViewport(tester, const Size(844, 390));
    tester.view.viewInsets = const FakeViewPadding(bottom: 220);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));
    await pumpBackgroundFrame(tester);

    expect(
      find.byKey(const ValueKey('codenect-animated-background')),
      findsOneWidget,
    );
    expect(find.text('CONNECT.'), findsNothing);
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a new player is not offered offline mode', (tester) async {
    setViewport(tester, const Size(844, 390));
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));

    expect(find.text('PLAY OFFLINE'), findsNothing);
    expect(find.text('Play offline'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('login offers an offline mode entry', (tester) async {
    setViewport(tester, const Size(844, 390));
    var enteredOfflineMode = false;
    await tester.pumpWidget(
      MaterialApp(
        home: LoginPage(onOfflineMode: () => enteredOfflineMode = true),
      ),
    );

    final offlineButton = find.text('PLAY OFFLINE');
    await tester.tap(offlineButton);
    await tester.pump();

    expect(enteredOfflineMode, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sign in validates email and password before authentication', (
    tester,
  ) async {
    setViewport(tester, const Size(844, 390));
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));

    await tester.tap(find.text('PRESS START'));
    await pumpBackgroundFrame(tester);

    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('player can switch to account creation and back', (tester) async {
    setViewport(tester, const Size(844, 390));
    await tester.pumpWidget(authAppWithRoutes());

    await tester.tap(find.text('New player? Create account'));
    await pumpBackgroundFrame(tester);

    expect(find.byKey(const ValueKey('create-name')), findsOneWidget);
    expect(find.byKey(const ValueKey('auth-email')), findsOneWidget);
    expect(find.byKey(const ValueKey('create-password')), findsOneWidget);
    expect(find.byKey(const ValueKey('confirm-password')), findsOneWidget);

    await tester.tap(find.text('Already a player? Log in'));
    await pumpBackgroundFrame(tester);
    expect(find.text('PRESS START'), findsOneWidget);
  });

  testWidgets('account creation validates required fields', (tester) async {
    setViewport(tester, const Size(844, 390));
    await tester.pumpWidget(authAppWithRoutes());
    await tester.tap(find.text('New player? Create account'));
    await pumpBackgroundFrame(tester);

    await tester.tap(find.byKey(const ValueKey('auth-submit')));
    await pumpBackgroundFrame(tester);

    expect(find.text('Enter a player name.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('account creation checks password confirmation', (tester) async {
    setViewport(tester, const Size(844, 390));
    await tester.pumpWidget(authAppWithRoutes());
    await tester.tap(find.text('New player? Create account'));
    await pumpBackgroundFrame(tester);

    await tester.enterText(find.byKey(const ValueKey('create-name')), 'Player');
    await tester.enterText(
      find.byKey(const ValueKey('auth-email')),
      'player@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('create-password')),
      'secret123',
    );
    await tester.enterText(
      find.byKey(const ValueKey('confirm-password')),
      'different',
    );
    await tester.tap(find.byKey(const ValueKey('auth-submit')));
    await pumpBackgroundFrame(tester);

    expect(find.text('Passwords do not match.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('password visibility can be toggled', (tester) async {
    setViewport(tester, const Size(844, 390));
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));

    final editablePassword = find.descendant(
      of: find.byKey(const ValueKey('login-password')),
      matching: find.byType(EditableText),
    );
    expect(tester.widget<EditableText>(editablePassword).obscureText, isTrue);

    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();

    expect(tester.widget<EditableText>(editablePassword).obscureText, isFalse);
  });

  testWidgets('password recovery requires an email before sending', (
    tester,
  ) async {
    setViewport(tester, const Size(844, 390));
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));

    await tester.tap(find.text('Forgot password?'));
    await pumpBackgroundFrame(tester);
    expect(find.byKey(const ValueKey('auth-email')), findsOneWidget);

    await tester.tap(find.text('SEND RESET LINK'));
    await pumpBackgroundFrame(tester);

    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('expired reset links can return to email entry', (tester) async {
    setViewport(tester, const Size(844, 390));
    await tester.pumpWidget(
      const MaterialApp(home: LoginPage(initialResetExpired: true)),
    );

    expect(
      find.byKey(const ValueKey('codenect-animated-background')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('auth-email')), findsNothing);
    await tester.tap(find.text('REQUEST NEW RESET LINK'));
    await pumpBackgroundFrame(tester);

    expect(find.byKey(const ValueKey('auth-email')), findsOneWidget);
    expect(find.text('SEND RESET LINK'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('wide layout renders without overflow', (tester) async {
    setViewport(tester, const Size(1280, 720));
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));
    await pumpBackgroundFrame(tester);

    expect(
      find.byKey(const ValueKey('codenect-animated-background')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('login-email')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('codenect-animated-background')),
      findsOneWidget,
    );
    expect(find.byType(SingleChildScrollView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('desktop registration form scrolls without overflowing', (
    tester,
  ) async {
    setViewport(tester, const Size(1280, 720));
    await tester.pumpWidget(authAppWithRoutes());
    await tester.tap(find.text('New player? Create account'));
    await pumpBackgroundFrame(tester);

    expect(find.byType(TextFormField), findsNWidgets(4));
    expect(find.byType(SingleChildScrollView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('short landscape window scrolls without overflowing', (
    tester,
  ) async {
    setViewport(tester, const Size(1280, 540));
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));
    await pumpBackgroundFrame(tester);

    expect(
      find.byKey(const ValueKey('codenect-animated-background')),
      findsOneWidget,
    );
    expect(find.byType(SingleChildScrollView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('very short landscape auth screens scroll without overflow', (
    tester,
  ) async {
    setViewport(tester, const Size(1095, 282));
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));

    expect(find.byType(SingleChildScrollView), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const MaterialApp(home: SignUpPage()));
    expect(
      find.byKey(const ValueKey('codenect-animated-background')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('phone landscape uses a compact side-by-side login layout', (
    tester,
  ) async {
    setViewport(tester, const Size(844, 390));
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));

    expect(
      find.byKey(const ValueKey('codenect-animated-background')),
      findsOneWidget,
    );
    expect(find.byType(SingleChildScrollView), findsOneWidget);
    expect(find.byKey(const ValueKey('login-email')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('phone landscape registration form scrolls without overflow', (
    tester,
  ) async {
    setViewport(tester, const Size(844, 390));
    await tester.pumpWidget(authAppWithRoutes());

    await tester.tap(find.text('New player? Create account'));
    await pumpBackgroundFrame(tester);

    expect(find.byKey(const ValueKey('auth-email')), findsOneWidget);
    expect(find.byKey(const ValueKey('create-name')), findsOneWidget);
    expect(find.byKey(const ValueKey('confirm-password')), findsOneWidget);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('narrow phone auth screens scroll without overflowing', (
    tester,
  ) async {
    setViewport(tester, const Size(320, 568));
    await tester.pumpWidget(authAppWithRoutes());

    expect(find.byType(SingleChildScrollView), findsNWidgets(2));
    expect(find.byKey(const ValueKey('login-email')), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.text('Create account'));
    await tester.tap(find.text('Create account'));
    await pumpBackgroundFrame(tester);
    expect(find.byKey(const ValueKey('auth-email')), findsOneWidget);
    expect(find.byKey(const ValueKey('create-name')), findsOneWidget);
    expect(find.byKey(const ValueKey('confirm-password')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('login fits requested phone sizes without overflow', (
    tester,
  ) async {
    const sizes = [
      Size(360, 640),
      Size(390, 844),
      Size(412, 915),
      Size(640, 360),
      Size(844, 390),
      Size(915, 412),
    ];

    for (final size in sizes) {
      setViewport(tester, size);
      await tester.pumpWidget(
        MaterialApp(home: LoginPage(key: ValueKey(size))),
      );
      await pumpBackgroundFrame(tester);

      expect(
        find.byKey(const ValueKey('codenect-animated-background')),
        findsOneWidget,
        reason: '$size',
      );
      expect(find.byType(TextFormField), findsNWidgets(2), reason: '$size');
      expect(tester.takeException(), isNull, reason: '$size');

      final signUpLink = find.text(
        size.width < 760 ? 'Create account' : 'New player? Create account',
      );
      await tester.tap(signUpLink);
      await pumpBackgroundFrame(tester);
      expect(find.byKey(const ValueKey('create-name')), findsOneWidget);
      expect(tester.takeException(), isNull, reason: '$size');
    }
  });

  testWidgets('signup mode fits landscape phone screens', (tester) async {
    for (final size in [
      const Size(640, 360),
      const Size(844, 390),
      const Size(915, 412),
    ]) {
      setViewport(tester, size);
      await tester.pumpWidget(
        MaterialApp(home: LoginPage(key: ValueKey(size))),
      );
      await pumpBackgroundFrame(tester);
      await tester.tap(
        find.text(
          size.width < 760 ? 'Create account' : 'New player? Create account',
        ),
      );
      await pumpBackgroundFrame(tester);

      expect(find.byKey(const ValueKey('create-name')), findsOneWidget);
      expect(find.byKey(const ValueKey('auth-email')), findsOneWidget);
      expect(find.byKey(const ValueKey('create-password')), findsOneWidget);
      expect(find.byKey(const ValueKey('confirm-password')), findsOneWidget);
      expect(find.text('Already a player? Log in'), findsOneWidget);
      expect(find.byType(SingleChildScrollView), findsOneWidget);
      expect(tester.takeException(), isNull, reason: '$size');
    }
  });

  testWidgets('short registration viewport scrolls without overflowing', (
    tester,
  ) async {
    setViewport(tester, const Size(320, 480));
    await tester.pumpWidget(const MaterialApp(home: SignUpPage()));
    await pumpBackgroundFrame(tester);

    expect(
      find.byKey(const ValueKey('codenect-animated-background')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('create-password')), findsOneWidget);
    expect(find.byKey(const ValueKey('confirm-password')), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.byKey(const ValueKey('create-password')));
    await pumpBackgroundFrame(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('loading screen fits a narrow mobile viewport', (tester) async {
    setViewport(tester, const Size(320, 480));
    await tester.pumpWidget(const MaterialApp(home: GameLoadingScreen()));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('LOADING'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('start adventure opens the room game', (tester) async {
    setViewport(tester, const Size(1280, 720));
    await tester.pumpWidget(
      MaterialApp(
        home: LobbyScreen(
          player: const PlayerConfig('Test Player', 0, 0, 1, 1, 1),
          onSignOut: () {},
          userId: 'test-user',
          progressStore: _MemoryProgressStore(GameProgress.initial),
        ),
      ),
    );

    await tester.tap(find.bySemanticsLabel('Start adventure'));
    await pumpBackgroundFrame(tester);
    await pumpBackgroundFrame(tester);
    expect(tester.takeException(), isNull);
    expect(find.byType(LobbySectionPage), findsOneWidget);
    expect(find.text('ENTER MISSION'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Enter mission'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(GameWidget<RoomGame>), findsOneWidget);
    expect(find.byTooltip('Toggle collision debug (C)'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('native lobby fits the landscape phone layout', (tester) async {
    setViewport(tester, const Size(844, 390));
    await tester.pumpWidget(
      MaterialApp(
        home: LobbyScreen(
          player: const PlayerConfig('Test Player', 0, 0, 1, 1, 1),
          onSignOut: () {},
          userId: 'test-user',
          progressStore: _MemoryProgressStore(GameProgress.initial),
        ),
      ),
    );
    await pumpBackgroundFrame(tester);

    expect(
      find.byKey(const ValueKey('codenect-animated-background')),
      findsOneWidget,
    );
    expect(find.text('YOUR NEXT CHAPTER'), findsOneWidget);
    expect(find.text('CURRENT MISSION'), findsOneWidget);
    expect(find.bySemanticsLabel('Start adventure'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.bySemanticsLabel('Current mission'));
    await pumpBackgroundFrame(tester);
    expect(find.text('Daily quest 1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('lobby navigation opens the native reference pages', (
    tester,
  ) async {
    setViewport(tester, const Size(844, 390));
    await tester.pumpWidget(
      MaterialApp(
        home: LobbyScreen(
          player: const PlayerConfig('Test Player', 0, 0, 1, 1, 1),
          onSignOut: () {},
          userId: 'test-user',
          progressStore: _MemoryProgressStore(GameProgress.initial),
        ),
      ),
    );
    await pumpBackgroundFrame(tester);

    final sections = <(String, String)>[
      ('Profile', 'Player profile'),
      ('Points', 'Your points'),
      ('Notifications', 'Notifications'),
      ('Settings', 'Settings'),
      ('Wardrobe', 'Wardrobe'),
      ('Start adventure', 'Choose your mission'),
    ];
    for (final (button, title) in sections) {
      await tester.tap(find.bySemanticsLabel(button));
      await pumpBackgroundFrame(tester);
      await pumpBackgroundFrame(tester);
      expect(tester.takeException(), isNull);
      expect(find.text(title), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Back to lobby').first);
      await pumpBackgroundFrame(tester);
      await tester.pump(const Duration(seconds: 2));
    }
  });

  testWidgets('quest rewards are saved once to the signed-in user', (
    tester,
  ) async {
    setViewport(tester, const Size(1280, 720));
    final progressStore = _MemoryProgressStore(GameProgress.initial);
    await tester.pumpWidget(
      MaterialApp(
        home: LobbyScreen(
          player: const PlayerConfig('Test Player', 0, 0, 1, 1, 1),
          onSignOut: () {},
          userId: 'account-123',
          progressStore: progressStore,
        ),
      ),
    );
    await pumpBackgroundFrame(tester);

    expect(progressStore.loadedUserId, 'account-123');
    await tester.tap(find.bySemanticsLabel('Current mission'));
    await pumpBackgroundFrame(tester);
    await tester.tap(find.text('Daily quest 1'));
    await pumpBackgroundFrame(tester);

    expect(progressStore.savedUserId, 'account-123');
    expect(progressStore.progress.experience, 25);
    expect(progressStore.progress.points, 10);
    expect(progressStore.progress.completedQuestIds, contains(0));

    await tester.tap(find.text('Daily quest 1'));
    await pumpBackgroundFrame(tester);

    expect(progressStore.progress.experience, 25);
    expect(progressStore.progress.points, 10);
    expect(progressStore.saveCount, 1);
    expect(tester.takeException(), isNull);
  });
}
