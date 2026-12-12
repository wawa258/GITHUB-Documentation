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

  testWidgets('the keyboard slides the screen up instead of shrinking it', (
    tester,
  ) async {
    await pumpScreen(tester, (_) {});
    final section = find.byKey(const ValueKey('create-player-section'));
    final sizeBefore = tester.getSize(section);

    // A tall keyboard covering the bottom 500 px, over the section box.
    expect(tester.getRect(section).bottom, greaterThan(720 - 500));
    await tester.tap(section);
    tester.view.viewInsets = const FakeViewPadding(bottom: 500);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 300));

    final rect = tester.getRect(section);
    expect(rect.bottom, lessThanOrEqualTo(720 - 500));
    expect(rect.top, greaterThanOrEqualTo(0));
    // Same size as before: the screen was not squeezed.
    expect(tester.getSize(section), sizeBefore);

    tester.view.resetViewInsets();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.getRect(section).bottom, greaterThan(720 - 500));
    expect(tester.takeException(), isNull);
  });
}
