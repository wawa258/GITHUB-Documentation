// Runs the real game and admin website against the local Firebase emulators,
// for the functional tests (Tables 12 and 13). The live project is never
// contacted: the project id is a "demo-" one, which only emulators accept.
//
//   flutter build web -t tool/live_test/main.dart -o build/live_test
//   open /?admin=1 for the administrator website
import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:codenect_project/main.dart' as app;
import 'package:codenect_project/room_game.dart';
import 'package:codenect_project/web/admin_web_app.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

void walk(void Function(Element) visit) {
  void go(Element e) {
    visit(e);
    e.visitChildren(go);
  }

  WidgetsBinding.instance.rootElement?.visitChildren(go);
}

RoomGame? game() {
  RoomGame? found;
  walk((e) {
    final w = e.widget;
    if (w is GameWidget && w.game is RoomGame) found = w.game! as RoomGame;
  });
  return found;
}

String? textOf(Widget w) => switch (w) {
  Text() => w.data ?? w.textSpan?.toPlainText(),
  EditableText() => '=${w.controller.text}',
  _ => null,
};

/// Every place where this text or ValueKey is on the screen.
List<Map<String, Object>> find(String what) {
  final at = <Map<String, Object>>[];
  walk((e) {
    final w = e.widget;
    final hit =
        textOf(w) == what ||
        (w.key is ValueKey && '${(w.key! as ValueKey).value}' == what);
    final box = hit ? e.findRenderObject() : null;
    if (box is RenderBox && box.hasSize && box.attached) {
      final c = box.localToGlobal(box.size.center(Offset.zero));
      at.add({
        'x': c.dx,
        'y': c.dy,
        'w': box.size.width,
        'h': box.size.height,
      });
    }
  });
  return at;
}

Object? run(String command, String arg) {
  final g = game();
  switch (command) {
    case 'find':
      return find(arg);
    case 'texts':
      final out = <String>[];
      walk((e) {
        final w = e.widget;
        final text = textOf(w);
        if (text != null && text.isNotEmpty) out.add(text);
        if (w.key is ValueKey<String>) {
          out.add('#${(w.key! as ValueKey<String>).value}');
        }
      });
      return out;
    case 'state':
      if (g == null) return null;
      return {
        'map': g.currentMap.value,
        'near': g.nearZone.value,
        'hint': g.objectiveHint.value,
        'door': g.lockedDoorMessage.value,
        'locked': g.controlsLocked,
        'overlays': g.overlays.activeOverlays.toList(),
        'x': g.player.position.x,
        'y': g.player.position.y,
      };
    // Skips the long walk across a map; doors, talks and tasks are then
    // used through the same calls as the buttons.
    case 'move':
      final [x, y] = arg.split(',').map(double.parse).toList();
      g!.player.position.setValues(x, y);
    case 'interact':
      g!.interact(arg);
  }
  return 'ok';
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  globalContext['capture'] = ((JSString command, JSString arg) =>
          jsonEncode(run(command.toDart, arg.toDart)).toJS)
      .toJS;
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: 'demo',
      appId: '1:1:web:1',
      messagingSenderId: '1',
      projectId: 'demo-codenect',
      authDomain: 'demo-codenect.firebaseapp.com',
    ),
  );
  await FirebaseAuth.instance.useAuthEmulator('127.0.0.1', 9099);
  FirebaseFirestore.instance.useFirestoreEmulator('127.0.0.1', 8080);
  if (Uri.base.queryParameters.containsKey('admin')) {
    runApp(AdminWebApp(backend: FirebaseAdminWebBackend()));
  } else {
    await app.main();
  }
}
