import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'firebase_options.dart';
import 'login_page.dart';
import 'room_game.dart';
import 'screens/game_loading_screen.dart';
import 'sign_up_page.dart';

const _roomGameOnly = bool.fromEnvironment('ROOM_GAME_ONLY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
  await SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late Future<void>? _startup = _roomGameOnly ? null : _initializeFirebase();

  Future<void> _initializeFirebase() async {
    final minimumSplashDuration = Future<void>.delayed(
      const Duration(milliseconds: 1200),
    );
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await minimumSplashDuration;
  }

  void _retryStartup() {
    setState(() => _startup = _initializeFirebase());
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
                if (snapshot.connectionState != ConnectionState.done) {
                  return const GameLoadingScreen();
                }
                if (snapshot.hasError) {
                  return GameLoadingScreen(
                    error: snapshot.error,
                    onRetry: _retryStartup,
                  );
                }
                return const AuthGate();
              },
            ),
    );
  }
}
