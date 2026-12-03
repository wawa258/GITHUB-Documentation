import 'package:codenect_project/room_game.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:codenect_project/services/game_state.dart';
import 'package:codenect_project/services/offline_game_progress_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  testWidgets('WASD movement regains focus after an overlay closes', (
    tester,
  ) async {
    final store = OfflineGameProgressStore(
      databaseFactory: databaseFactoryFfi,
      databasePath: inMemoryDatabasePath,
    );
    addTearDown(store.close);

    await tester.pumpWidget(
      MaterialApp(
        home: RoomScreen(
          gameState: GameState(userId: 'keyboard-controls-test', store: store),
          startAtTown: true,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    final game =
        tester
            .widget<GameWidget<RoomGame>>(find.byType(GameWidget<RoomGame>))
            .game ??
        (throw StateError('The room game was not attached.'));

    game.showOverlay('exitBlocked');
    await tester.pump();
    game.hideOverlay('exitBlocked');
    await tester.pump();
    await tester.pump();

    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyW);
    expect(game.movementDirection.y, -1);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyW);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyA);
    expect(game.movementDirection.x, -1);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyA);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyS);
    expect(game.movementDirection.y, 1);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyS);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyD);
    expect(game.movementDirection.x, 1);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyD);

    expect(game.movementDirection.length, 0);
  });
}
