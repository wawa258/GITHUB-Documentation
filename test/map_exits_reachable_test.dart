import 'package:codenect_project/data/map_object_ids.dart';
import 'package:codenect_project/room_game.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every door, road and exit must be touchable by the player's feet, walking
/// from where the player enters the map.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const step = 2;

  Rect feetAt(double x, double y) => Rect.fromLTWH(
    x + playerFootHitboxX,
    y + playerFootHitboxY,
    playerFootHitboxWidth,
    playerFootHitboxHeight,
  );

  final mapNames = {for (final route in mapTriggerRegistry) route.mapName};
  for (final mapName in mapNames) {
    test('every exit of $mapName can be walked to', () async {
      final game = RoomGame(startAtTown: true, enforceLevelOrder: false);
      final map = (await game.loadMap(mapName)).tileMap.map;
      final walls = RoomGame.collisionBoundsFromMap(map);
      final columns = (map.width * 32 - 32) ~/ step + 1;
      final rows = (map.height * 32 - 32) ~/ step + 1;
      // 0 = free, 1 = blocked, 2 = reached.
      final cells = List<int>.filled(columns * rows, 0);
      for (final wall in walls) {
        for (var row = 0; row < rows; row++) {
          final y = row * step.toDouble();
          if (feetAt(0, y).bottom <= wall.top ||
              feetAt(0, y).top >= wall.bottom) {
            continue;
          }
          for (var column = 0; column < columns; column++) {
            if (feetAt(column * step.toDouble(), y).overlaps(wall)) {
              cells[row * columns + column] = 1;
            }
          }
        }
      }

      final spawn = RoomGame.playerSpawnFromMap(
        map,
        objectName: mapObjectMaps[mapName]!.spawnObjectId,
        mapName: mapName,
      );
      // The free spot nearest to the spawn (the game pushes a player out of
      // a wall the same way).
      var start = -1;
      var nearest = double.infinity;
      for (var i = 0; i < cells.length; i++) {
        if (cells[i] != 0) continue;
        final dx = (i % columns) * step - spawn.x;
        final dy = (i ~/ columns) * step - spawn.y;
        final distance = dx * dx + dy * dy;
        if (distance < nearest) {
          nearest = distance;
          start = i;
        }
      }
      final queue = [start];
      cells[start] = 2;
      while (queue.isNotEmpty) {
        final i = queue.removeLast();
        final column = i % columns;
        for (final next in [
          if (column > 0) i - 1,
          if (column < columns - 1) i + 1,
          i - columns,
          i + columns,
        ]) {
          if (next < 0 || next >= cells.length || cells[next] != 0) continue;
          cells[next] = 2;
          queue.add(next);
        }
      }

      for (final zone in game.interactZonesFromMap(map, mapName: mapName)) {
        if (!zone.activateOnTouch) continue;
        final area = zone.toRect();
        var reached = false;
        for (var i = 0; i < cells.length && !reached; i++) {
          reached =
              cells[i] == 2 &&
              feetAt(
                (i % columns) * step.toDouble(),
                (i ~/ columns) * step.toDouble(),
              ).overlaps(area);
        }
        expect(reached, isTrue, reason: '$mapName: ${zone.action} at $area');
      }
    });
  }
}
