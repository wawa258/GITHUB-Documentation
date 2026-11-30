import 'package:codenect_project/room_game.dart';
import 'package:flame/components.dart';
import 'package:flame_tiled/flame_tiled.dart' show TiledMap;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<TiledMap> loadRoomMap() async {
  final contents = await rootBundle.loadString('assets/maps/room.tmx');
  return TiledMap.fromString(
    contents,
    (path) async => throw StateError('Unexpected external Tiled asset: $path'),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'room collision rectangles come from the Tiled collision layer',
    () async {
      final map = await loadRoomMap();
      final collisions = RoomGame.collisionBoundsFromMap(map);

      expect(collisions, hasLength(15));
      expect(
        collisions,
        contains(const Rect.fromLTWH(64.7555, 62.4834, 254.478, 32.3777)),
      );
      expect(collisions, contains(const Rect.fromLTWH(131, 68, 59, 41.3333)));
    },
  );

  test('player spawn comes from the named Tiled player object', () async {
    final map = await loadRoomMap();
    final spawn = RoomGame.playerSpawnFromMap(map);

    expect(spawn.x, closeTo(93.9086, 0.0001));
    expect(spawn.y, closeTo(159.514, 0.0001));
  });

  test('movement input is cardinal and can be stopped', () {
    final game = RoomGame();

    game.setMovementDirection(Vector2(1, 1));
    expect(game.movementDirection.x, 1);
    expect(game.movementDirection.y, 0);

    game.setMovementDirection(Vector2.zero());
    expect(game.movementDirection.length, 0);
  });

  test('room loads map, sprite layers, and the Tiled spawn', () async {
    final game = RoomGame();
    await game.onLoad();

    expect(game.player.position.x, closeTo(93.9086, 0.0001));
    expect(game.player.position.y, closeTo(159.514, 0.0001));
    expect(game.collisionBounds, hasLength(15));
  });

  test(
    'intro activates on the first update after loading and only once',
    () async {
      final game = RoomGame();

      await game.onLoad();
      game.update(0);

      expect(game.introShown, isTrue);
      expect(game.introSequenceStarted.value, isTrue);
      expect(game.inputLocked.value, isTrue);
      expect(game.isIntroActive, isFalse);

      game.inputLocked.value = false;
      game.update(0);

      expect(game.overlays.isActive('intro'), isFalse);
      expect(game.inputLocked.value, isFalse);
      expect(game.introSequenceStarted.value, isTrue);
    },
  );

  test(
    'camera fits and centers the room using the actual map dimensions',
    () async {
      final game = RoomGame();
      await game.onLoad();
      game.onGameResize(Vector2(640, 360));

      expect(game.camera.viewfinder.position.x, closeTo(160, 0.0001));
      expect(game.camera.viewfinder.position.y, closeTo(160, 0.0001));
      expect(game.camera.viewfinder.zoom, closeTo(1.125, 0.0001));
    },
  );
}
