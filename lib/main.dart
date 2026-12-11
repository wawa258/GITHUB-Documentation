import 'dart:async';

import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, debugPrint, defaultTargetPlatform, kDebugMode, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_display_settings.dart';
import 'firebase_options.dart';
import 'login_page.dart';
import 'room_game.dart';
import 'screens/game_loading_screen.dart';
import 'screens/startup_steps.dart';
import 'services/audioplayers_backend.dart';
import 'services/game_audio.dart';
import 'services/offline_game_progress_store.dart';
import 'sign_up_page.dart';
import 'ui/press_enter_screen.dart';
import 'services/connection_status.dart';

const _roomGameOnly = bool.fromEnvironment('ROOM_GAME_ONLY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(appPreferredOrientations);
  // Full screen everywhere: no status bar or navigation bar.
  await FullScreenKeeper.instance.start();
  final speaker = AudioplayersBackend();
  GameAudio.instance.attach(speaker);
  // Load every sound now so the first footstep or click isn't late.
  unawaited(speaker.preload());
  unawaited(GameAudio.instance.loadSettings(_DeviceAudioSettings()));
  // Silence when the app goes to the background, on every screen.
  WidgetsBinding.instance.addObserver(GameAudioLifecycle());
  // The offline icon follows the real connection (checked, not guessed).
  ConnectionStatus.instance.start();
  runApp(const MyApp());
}

/// Music and sound on/off, kept in the phone's database.
class _DeviceAudioSettings implements AudioSettingsStore {
  OfflineGameProgressStore get _store => OfflineGameProgressStore.instance;

  @override
  Future<String?> setting(String key) => _store.setting(key);

  @override
  Future<void> setSetting(String key, String value) =>
      _store.setSetting(key, value);
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _loaded = false;
  bool _hasEnteredTitleScreen = false;

  Future<void> _initializeFirebase() async {
    if (Firebase.apps.isNotEmpty) return;
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await _activateAppCheck();
  }

  /// App Check on Android proves requests come from the real Codenect app.
  /// Play Integrity only verifies installs from Google Play; until App Check
  /// is enforced in the Firebase console, other installs keep working.
  Future<void> _activateAppCheck() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await FirebaseAppCheck.instance.activate(
        providerAndroid: kDebugMode
            ? const AndroidDebugProvider()
            : const AndroidPlayIntegrityProvider(),
      );
    } on Object catch (error) {
      // Never stop the game from starting because of App Check.
      debugPrint('App Check not active: $error');
    }
  }

  void _onLoaded() {
    if (_loaded || !mounted) return;
    setState(() => _loaded = true);
  }

  Widget _home() {
    if (!_loaded) {
      return GameLoadingScreen(
        steps: startupSteps(services: _initializeFirebase),
        onComplete: _onLoaded,
      );
    }
    if (!_hasEnteredTitleScreen) {
      return PressEnterScreen(
        onEnter: () => setState(() => _hasEnteredTitleScreen = true),
      );
    }
    return const AuthGate();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Codenect',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0D0620),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8F6BFF),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      routes: {SignUpPage.routeName: (_) => const SignUpPage()},
      home: _roomGameOnly ? const RoomScreen() : _home(),
    );
  }
}
