import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_display_settings.dart';
import 'firebase_options.dart';
import 'login_page.dart';
import 'room_game.dart';
import 'screens/game_loading_screen.dart';
import 'screens/startup_steps.dart';
import 'sign_up_page.dart';
import 'ui/press_enter_screen.dart';

const _roomGameOnly = bool.fromEnvironment('ROOM_GAME_ONLY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(appPreferredOrientations);
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    await SystemChrome.setEnabledSystemUIMode(appSystemUiMode);
  }
  runApp(const MyApp());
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
