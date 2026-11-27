import 'package:codenect_project/room_game.dart';
import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('walkability cells toggle and ignore out-of-bounds coordinates', () {
    final game = RoomGame(
      characterImage: 'male_01_2.png',
      walkabilityEditing: true,
    );

    expect(game.isWalkableAt(2, 3), isTrue);
    game.toggleWalkableCell(2, 3);
    expect(game.isWalkableAt(2, 3), isFalse);

    game.toggleWalkableCell(-1, 3);
    game.toggleWalkableCell(2, 10);
    expect(game.isWalkableAt(2, 3), isFalse);
  });

  test('blocked tiles and positions outside the room cannot be entered', () {
    final game = RoomGame(characterImage: 'male_01_2.png');

    expect(game.canWalk(Vector2(176, 240)), isTrue);
    game.toggleWalkableCell(5, 7);
    expect(game.canWalk(Vector2(176, 240)), isFalse);
    expect(game.canWalk(Vector2(-1, 160)), isFalse);
  });

  test('the edited room path is the default movement barrier map', () {
    final game = RoomGame(characterImage: 'male_01_2.png');

    expect(game.saveWalkabilityMap(), RoomGame.defaultWalkabilityMap);
    expect(game.canWalk(Vector2(80, 112)), isTrue);
    expect(game.canWalk(Vector2(144, 112)), isFalse);
  });

  test('saved walkability map records walkable dots and blocking barriers', () {
    final walkableMap = List.filled(
      RoomGame.gridSize,
      '.' * RoomGame.gridSize,
    ).join('\n');
    final game = RoomGame(
      characterImage: 'male_01_2.png',
      walkabilityMap: walkableMap,
    );
    game.toggleWalkableCell(2, 3);
    game.toggleWalkableCell(3, 3);

    final savedMap = game.saveWalkabilityMap();
    final savedRows = savedMap.split('\n');
    expect(savedRows, hasLength(RoomGame.gridSize));
    expect(savedRows[3], '..##......');

    final restored = RoomGame(
      characterImage: 'male_01_2.png',
      walkabilityMap: savedMap,
    );
    expect(restored.isWalkableAt(2, 3), isFalse);
    expect(restored.isWalkableAt(4, 3), isTrue);
    expect(restored.canWalk(Vector2(80, 112)), isFalse);
    expect(restored.saveWalkabilityMap(), savedMap);
  });

  test('loading an invalid walkability map reports its format error', () {
    final game = RoomGame(characterImage: 'male_01_2.png');

    expect(
      () => game.loadWalkabilityMap('..#'),
      throwsA(isA<FormatException>()),
    );
    expect(game.isWalkableAt(0, 0), isFalse);
  });
}
