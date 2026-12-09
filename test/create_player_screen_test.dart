import 'package:codenect_project/create_player_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpScreen(
    WidgetTester tester,
    void Function(PlayerConfig) onStart,
  ) async {
    tester.view
      ..physicalSize = const Size(1280, 720)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(home: CreatePlayerScreen(onStart: onStart)),
    );
    // The character sprites load from assets in real time.
    for (var i = 0; i < 50; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      if (find.text('START ADVENTURE').evaluate().isNotEmpty) break;
    }
    expect(find.text('START ADVENTURE'), findsOneWidget);
  }

  testWidgets('a new player gives a full name; the section is optional', (
    tester,
  ) async {
    PlayerConfig? started;
    await pumpScreen(tester, (player) => started = player);

    expect(find.text('FULL NAME'), findsOneWidget);
    expect(find.text('SECTION'), findsOneWidget);
    expect(find.text('(OPTIONAL)'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('create-player-name')),
      'Jun',
    );
    await tester.tap(find.text('START ADVENTURE'));
    await tester.pump();
    expect(find.text('Enter your full name.'), findsOneWidget);
    expect(started, isNull);

    await tester.enterText(
      find.byKey(const ValueKey('create-player-full-name')),
      '  Juan   Dela Cruz ',
    );
    await tester.tap(find.text('START ADVENTURE'));
    await tester.pump();
    expect(started, isNotNull);
    expect(started!.name, 'Jun');
    expect(started!.fullName, 'Juan Dela Cruz');
    expect(started!.section, '');
    expect(tester.takeException(), isNull);
  });

  testWidgets('the section is saved when given', (tester) async {
    PlayerConfig? started;
    await pumpScreen(tester, (player) => started = player);
    await tester.enterText(
      find.byKey(const ValueKey('create-player-name')),
      'Bea',
    );
    await tester.enterText(
      find.byKey(const ValueKey('create-player-full-name')),
      'Beatrice Santos',
    );
    await tester.enterText(
      find.byKey(const ValueKey('create-player-section')),
      'Grade 10 - Rizal',
    );
    await tester.tap(find.text('START ADVENTURE'));
    await tester.pump();
    expect(started!.section, 'Grade 10 - Rizal');

    // Saved and read back with the character.
    final copy = PlayerConfig.tryParse(started!.toJson())!;
    expect(copy.fullName, 'Beatrice Santos');
    expect(copy.section, 'Grade 10 - Rizal');
  });
}
