import 'package:codenect_project/data/map_object_ids.dart';
import 'package:codenect_project/room_game.dart';
import 'package:flame_tiled/flame_tiled.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every map's tile atlas must fit in a 4096 x 4096 texture: many cheaper
/// phones' GPUs cannot hold anything bigger, and the map would show black.
/// If this fails after a map edit, run tool/maps/reshape_tall_tilesets.py
/// (a tileset picture taller than 4096 px) or remove unused big tilesets.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every map atlas fits the smallest phone GPU texture', () async {
    final game = RoomGame(startAtTown: true);
    await game.onLoad();
    const maps = [
      MapNames.tutorialRoom,
      MapNames.miaRoom,
      MapNames.schoolInterior,
      MapNames.clinic,
      MapNames.library,
      MapNames.store,
      MapNames.waterStation,
      MapNames.airport,
      MapNames.hotel,
      MapNames.busStation,
      MapNames.airportTerminal,
      MapNames.town,
    ];
    for (final name in maps) {
      TiledAtlas.atlasMap.clear();
      await game.loadMap(name);
      expect(TiledAtlas.atlasMap, isNotEmpty, reason: name);
      for (final atlas in TiledAtlas.atlasMap.values) {
        final image = atlas.atlas!;
        expect(
          image.width <= RoomGame.maxAtlasSize &&
              image.height <= RoomGame.maxAtlasSize,
          isTrue,
          reason: '$name atlas is ${image.width}x${image.height}',
        );
      }
    }
  });
}
