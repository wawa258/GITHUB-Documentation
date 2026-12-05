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
  late Future<void>? _startup = _roomGameOnly ? null : _initializeFirebase();
  bool _hasEnteredTitleScreen = false;
  bool _loadingAnimationComplete = false;

  Future<void> _initializeFirebase() async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }

  void _retryStartup() {
    setState(() {
      _loadingAnimationComplete = false;
      _startup = _initializeFirebase();
    });
  }

  void _onLoadingAnimationComplete() {
    if (_loadingAnimationComplete || !mounted) return;
    setState(() => _loadingAnimationComplete = true);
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
      home: _roomGameOnly
          ? const RoomScreen()
          : FutureBuilder<void>(
              future: _startup,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return GameLoadingScreen(
                    key: ValueKey(_startup),
                    error: snapshot.error,
                    onRetry: _retryStartup,
                  );
                }
                if (snapshot.connectionState != ConnectionState.done ||
                    !_loadingAnimationComplete) {
                  return GameLoadingScreen(
                    key: ValueKey(_startup),
                    onComplete: _onLoadingAnimationComplete,
                  );
                }
                if (!_hasEnteredTitleScreen) {
                  return PressEnterScreen(
                    onEnter: () =>
                        setState(() => _hasEnteredTitleScreen = true),
                  );
                }
                return const AuthGate();
              },
            ),
    );
  }
}
