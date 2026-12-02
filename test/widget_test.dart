import 'package:flame/game.dart';
import 'package:codenect_project/create_player_screen.dart';
import 'package:codenect_project/login_page.dart';
import 'package:codenect_project/room_game.dart';
import 'package:codenect_project/screens/game_loading_screen.dart';
import 'package:codenect_project/screens/lobby_screen.dart';
import 'package:codenect_project/services/game_progress_service.dart';
import 'package:codenect_project/sign_up_page.dart';
import 'package:flutter/material.dart';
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

  testWidgets(
    'loading screen renders the Codenect SVG with progress feedback',
    (tester) async {
      setViewport(tester, const Size(1280, 720));
      await tester.pumpWidget(const MaterialApp(home: GameLoadingScreen()));
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('LOADING GAME'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('login screen provides sign-in options and fields', (
    tester,
  ) async {
    setViewport(tester, const Size(800, 1000));
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));

    expect(find.text('PLAYER LOGIN'), findsNWidgets(2));
    expect(find.text('Google'), findsOneWidget);
    expect(find.text('Facebook'), findsOneWidget);
    expect(find.text('PRESS START'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('login offers an offline mode entry', (tester) async {
    setViewport(tester, const Size(800, 1000));
    var enteredOfflineMode = false;
    await tester.pumpWidget(
      MaterialApp(
        home: LoginPage(onOfflineMode: () => enteredOfflineMode = true),
      ),
    );

    final offlineButton = find.text('PLAY OFFLINE');
    await tester.ensureVisible(offlineButton);
    await tester.tap(offlineButton);
    await tester.pump();

    expect(enteredOfflineMode, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sign in validates email and password before authentication', (
    tester,
  ) async {
    setViewport(tester, const Size(800, 1000));
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));

    await tester.tap(find.text('PRESS START'));
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(find.text('Use at least 6 characters.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('player can switch to account creation and back', (tester) async {
    setViewport(tester, const Size(800, 1100));
    await tester.pumpWidget(authAppWithRoutes());

    await tester.ensureVisible(find.text('New player? Create account'));
    await tester.tap(find.text('New player? Create account'));
    await tester.pumpAndSettle();

    expect(find.text('NEW PLAYER'), findsNWidgets(2));
    expect(find.text('PLAYER NAME'), findsOneWidget);
    expect(find.text('CONFIRM PASSWORD'), findsOneWidget);
    expect(find.text('CREATE ACCOUNT'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(4));

    await tester.ensureVisible(find.text('Already a player? Sign in'));
    await tester.tap(find.text('Already a player? Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('PLAYER LOGIN'), findsNWidgets(2));
  });

  testWidgets('account creation validates required fields', (tester) async {
    setViewport(tester, const Size(800, 1100));
    await tester.pumpWidget(authAppWithRoutes());
    await tester.ensureVisible(find.text('New player? Create account'));
    await tester.tap(find.text('New player? Create account'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('CREATE ACCOUNT'));
    await tester.tap(find.text('CREATE ACCOUNT'));
    await tester.pumpAndSettle();

    expect(find.text('Enter a player name.'), findsOneWidget);
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(find.text('Use at least 6 characters.'), findsOneWidget);
    expect(find.text('Confirm your password.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('password visibility can be toggled', (tester) async {
    setViewport(tester, const Size(800, 1000));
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

  testWidgets('wide layout renders without overflow', (tester) async {
    setViewport(tester, const Size(1280, 720));
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));
    await tester.pumpAndSettle();

    expect(find.text('PLAYER LOGIN'), findsNWidgets(2));
    expect(find.byKey(const ValueKey('login-email')), findsOneWidget);
    expect(find.byKey(const ValueKey('left-panel-artwork')), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName ==
                'assets/images/left-panel_loginpart.png',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('desktop registration form remains scrollable', (tester) async {
    setViewport(tester, const Size(1280, 720));
    await tester.pumpWidget(authAppWithRoutes());
    await tester.ensureVisible(find.text('New player? Create account'));
    await tester.tap(find.text('New player? Create account'));
    await tester.pumpAndSettle();

    expect(find.byType(TextFormField), findsNWidgets(4));
    expect(tester.takeException(), isNull);
  });

  testWidgets('short landscape window uses the scrollable stacked layout', (
    tester,
  ) async {
    setViewport(tester, const Size(1280, 540));
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));
    await tester.pumpAndSettle();

    expect(find.text('PLAYER LOGIN'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('phone landscape uses a compact side-by-side login layout', (
    tester,
  ) async {
    setViewport(tester, const Size(844, 390));
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));

    expect(
      find.byKey(const ValueKey('mobile-landscape-brand')),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName ==
                'assets/images/left-panel_loginpart.png',
      ),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('landscape-form-scroll')), findsOneWidget);
    expect(find.byKey(const ValueKey('login-email')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('phone landscape registration form stays scrollable', (
    tester,
  ) async {
    setViewport(tester, const Size(844, 390));
    await tester.pumpWidget(authAppWithRoutes());

    await tester.ensureVisible(find.text('New player? Create account'));
    await tester.tap(find.text('New player? Create account'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('create-email')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('create-confirm-password')),
      findsOneWidget,
    );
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
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(GameWidget<RoomGame>), findsOneWidget);
    expect(find.byTooltip('Toggle collision debug (C)'), findsNothing);
    expect(tester.takeException(), isNull);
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
    await tester.pumpAndSettle();

    expect(progressStore.loadedUserId, 'account-123');
    await tester.tap(find.bySemanticsLabel('Daily quest 1'));
    await tester.pumpAndSettle();

    expect(progressStore.savedUserId, 'account-123');
    expect(progressStore.progress.experience, 25);
    expect(progressStore.progress.points, 10);
    expect(progressStore.progress.completedQuestIds, contains(0));

    await tester.tap(find.bySemanticsLabel('Daily quest 1'));
    await tester.pumpAndSettle();

    expect(progressStore.progress.experience, 25);
    expect(progressStore.progress.points, 10);
    expect(progressStore.saveCount, 1);
    expect(tester.takeException(), isNull);
  });
}
