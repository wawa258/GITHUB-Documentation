import 'package:codenect_project/room_game.dart';
import 'package:flame/components.dart';
import 'package:flame/camera.dart';
import 'package:flame_tiled/flame_tiled.dart' show FlameTsxProvider, TiledMap;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<TiledMap> loadRoomMap() async {
  final contents = await rootBundle.loadString('assets/maps/room.tmx');
  return TiledMap.fromString(
    contents,
    (path) => FlameTsxProvider.parse(path, rootBundle, 'assets/maps/'),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'room collision rectangles come from the Tiled collision layer',
    () async {
      final map = await loadRoomMap();
      final collisions = RoomGame.collisionBoundsFromMap(map);

      expect(collisions, hasLength(12));
      expect(
        collisions,
        contains(const Rect.fromLTWH(62.75, 69, 67.75, 25.25)),
      );
    },
  );

  test('player spawn comes from the named Tiled player object', () async {
    final map = await loadRoomMap();
    final spawn = RoomGame.playerSpawnFromMap(
      map,
      objectName: 'spawn_point',
      mapName: 'room.tmx',
    );

    expect(spawn.x, closeTo(77.4491, 0.0001));
    expect(spawn.y, closeTo(146.293, 0.0001));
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

    expect(game.player.position.x, closeTo(77.4491, 0.0001));
    expect(game.player.position.y, closeTo(146.293, 0.0001));
    expect(game.collisionBounds, hasLength(12));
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
      expect(game.camera.viewfinder.zoom, closeTo(360 / (320 * 1.1), 0.0001));
    },
  );

  test(
    'town camera fills wide screens without fixed-resolution side bars',
    () async {
      final game = RoomGame(startAtTown: true);
      await game.onLoad();
      game.onGameResize(Vector2(640, 360));

      expect(game.camera.viewport, isA<MaxViewport>());
      expect(game.camera.viewfinder.zoom, 0.75);
    },
  );

  test(
    'town rendering keeps the camera and player sprites on the pixel grid',
    () async {
      final game = RoomGame(startAtTown: true);
      await game.onLoad();

      for (final viewport in [
        Vector2(640, 360),
        Vector2(844, 390),
        Vector2(915, 412),
      ]) {
        game.onGameResize(viewport);

        final zoom = game.camera.viewfinder.zoom;
        expect(zoom, viewport.x == 640 ? 0.75 : 1.5);
        expect(32 * zoom, closeTo((32 * zoom).roundToDouble(), 1e-8));
        final screenOrigin =
            viewport / 2 - game.camera.viewfinder.position * zoom;
        expect(screenOrigin.x, closeTo(screenOrigin.x.roundToDouble(), 1e-8));
        expect(screenOrigin.y, closeTo(screenOrigin.y.roundToDouble(), 1e-8));

        if (viewport.x > 640) {
          final screenPlayerCenter =
              (game.player.center - game.camera.viewfinder.position) * zoom +
              viewport / 2;
          expect(screenPlayerCenter.x, closeTo(viewport.x / 2, 1));
          expect(screenPlayerCenter.y, closeTo(viewport.y / 2, 1));
        }
      }

      game.setMovementDirection(Vector2(1, 0));
      game.player.update(1 / 60);
      final player = game.player;
      final spriteLayers = player.children
          .whereType<SpriteAnimationComponent>();
      expect(spriteLayers, hasLength(3));
      for (final sprite in spriteLayers) {
        final renderedX = player.position.x + sprite.position.x;
        final renderedY = player.position.y + sprite.position.y;
        expect(renderedX, closeTo(renderedX.roundToDouble(), 1e-8));
        expect(renderedY, closeTo(renderedY.roundToDouble(), 1e-8));
      }
    },
  );
}
