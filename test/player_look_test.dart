import 'package:codenect_project/create_player_screen.dart';
import 'package:codenect_project/room_game.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the character made at the start is the one in the game', () async {
    const made = PlayerConfig('Jun', 1, 2, 2, 0, 2);
    final look = PlayerLook.of(made);
    expect(look.skin, 2);
    expect(look.hairLength, 2);
    expect(look.hairColor, 0);
    expect(look.outfit, 2);
    // The same rows the character screen draws.
    expect(look.bodyRow, bodyRow(2, 2));
    expect(look.hairRow, hairRow(2, 0));
    expect(look.backRow, backRow(0));
    expect(look.showBack, isTrue, reason: 'long hair shows behind the head');

    final game = RoomGame(
      initialOutfit: PlayerOutfit.female,
      initialLook: look,
    );
    await game.onLoad();
    expect(game.player.look.bodyRow, look.bodyRow);
    expect(game.player.look.hairRow, look.hairRow);

    // The HUD portrait is drawn with the same look.
    final portrait = game.avatarImages.value!;
    expect(portrait, hasLength(1));
    expect(portrait.single.width, 96);
    expect(portrait.single.height, 32);
  });

  test('short hair hides the hair behind the head', () {
    expect(const PlayerLook(hairLength: 0).showBack, isFalse);
    expect(const PlayerLook(hairLength: 1).showBack, isFalse);
  });
}
