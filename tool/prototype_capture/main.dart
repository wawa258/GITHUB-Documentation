// Opens the real game screens with sample data, for taking the prototype
// pictures. It never starts Firebase, so no account or live data is touched.
//
//   flutter build web -t tool/prototype_capture/main.dart \
//       -o build/prototype_capture
import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:codenect_project/create_player_screen.dart';
import 'package:codenect_project/login_page.dart';
import 'package:codenect_project/room_game.dart';
import 'package:codenect_project/models/game_flow_progress.dart';
import 'package:codenect_project/screens/account_pages.dart';
import 'package:codenect_project/screens/lobby_screen.dart';
import 'package:codenect_project/screens/startup_steps.dart';
import 'package:codenect_project/services/game_progress_service.dart';
import 'package:codenect_project/services/game_state.dart';
import 'package:codenect_project/ui/press_enter_screen.dart';
import 'package:codenect_project/web/admin_web_app.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import 'sample_admin.dart';

const uid = 'prototype-mika';
const player = PlayerConfig(
  'Mika', 1, 0, 2, 0, 1, //
  fullName: 'Mika Rivera',
  section: 'IT-1A',
);

final navigator = GlobalKey<NavigatorState>();

class MemoryProgress implements GameProgressStore {
  @override
  Future<GameProgress> load(String userId) async => GameProgress.initial;
  @override
  Future<GameProgress> completeQuest(String userId, int questId) async =>
      GameProgress.initial;
}

Widget screen(String name) => switch (name) {
  'title' => PressEnterScreen(onEnter: () {}),
  'login' => const LoginScreen(),
  'signup' => const LoginScreen(initialSignUp: true),
  'create' => CreatePlayerScreen(
    onBack: () {},
    onStart: (_) =>
        showPrivacySecurityDialog(navigator.currentContext!, askToAgree: true),
  ),
  'lobby' => LobbyScreen(
    key: UniqueKey(),
    player: player,
    userId: uid,
    onSignOut: () {},
    progressStore: MemoryProgress(),
  ),
  'admin-sign-in' => AdminWebApp(backend: SampleAdmin(signedIn: false)),
  'admin' => AdminWebApp(backend: SampleAdmin(signedIn: true)),
  _ => const SizedBox(),
};

void walk(void Function(Element) visit) {
  void go(Element e) {
    visit(e);
    e.visitChildren(go);
  }

  WidgetsBinding.instance.rootElement!.visitChildren(go);
}

RoomGame game() {
  RoomGame? found;
  walk((e) {
    final w = e.widget;
    if (w is GameWidget && w.game is RoomGame) found = w.game! as RoomGame;
  });
  return found!;
}

/// Where the widget with this text or ValueKey is on the screen.
Map<String, Object>? find(String what) {
  Map<String, Object>? at;
  walk((e) {
    final w = e.widget;
    final hit =
        (w is Text && (w.data ?? w.textSpan?.toPlainText()) == what) ||
        (w.key is ValueKey && '${(w.key! as ValueKey).value}' == what);
    final box = hit ? e.findRenderObject() : null;
    if (box is RenderBox && box.hasSize) {
      final c = box.localToGlobal(box.size.center(Offset.zero));
      at = {'x': c.dx, 'y': c.dy, 'w': box.size.width, 'h': box.size.height};
    }
  });
  return at;
}

Future<Object?> run(String command, String arg) async {
  switch (command) {
    case 'show':
      unawaited(
        navigator.currentState!.pushAndRemoveUntil(
          PageRouteBuilder<void>(pageBuilder: (_, _, _) => screen(arg)),
          (_) => false,
        ),
      );
    case 'flow':
      await GameState(userId: uid).saveGameFlowProgress(
        const GameFlowProgress(
          tutorialCompleted: true,
          busVideoSeen: true,
          introDialogueSeen: true,
          tutorialChoiceMade: true,
        ),
      );
    case 'find':
      return find(arg);
    case 'texts':
      final out = <String>[];
      walk((e) {
        final w = e.widget;
        if (w is Text) out.add(w.data ?? w.textSpan?.toPlainText() ?? '');
        if (w.key is ValueKey<String>) {
          out.add('#${(w.key! as ValueKey<String>).value}');
        }
      });
      return out;
    case 'state':
      final g = game();
      return {
        'map': g.currentMap.value,
        'near': g.nearZone.value,
        'hint': g.objectiveHint.value,
        'locked': g.controlsLocked,
        'overlays': g.overlays.activeOverlays.toList(),
        'x': g.player.position.x,
        'y': g.player.position.y,
      };
    case 'move':
      final [x, y] = arg.split(',').map(double.parse).toList();
      game().player.position.setValues(x, y);
    case 'push':
      final [x, y] = arg.split(',').map(double.parse).toList();
      game().setMovementDirection(Vector2(x, y));
    case 'interact':
      game().interact(arg);
    case 'endTalk':
      await game().finishMiaDialogue();
  }
  return 'ok';
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  globalContext['capture'] = ((JSString command, JSString arg) => run(
    command.toDart,
    arg.toDart,
  ).then((v) => jsonEncode(v).toJS).toJS).toJS;
  runApp(
    MaterialApp(
      navigatorKey: navigator,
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
      home: Builder(
        builder: (context) {
          // The same start-up work as the app (fonts, pictures), without
          // its Firebase step.
          for (final step in startupSteps(services: () async {})) {
            unawaited(
              Future<void>(() async => step.run(context, (_) {}))
                  .catchError((Object e) => debugPrint('step: $e')),
            );
          }
          return const SizedBox();
        },
      ),
    ),
  );
}
