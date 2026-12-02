import 'package:codenect_project/data/game_hud_strings.dart';
import 'package:codenect_project/ui/game_pause_menu.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('settings returns to the pause menu', (tester) async {
    var continued = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GamePauseMenu(
            onContinue: () => continued = true,
            onSettings: () => showGameSettingsDialog(
              tester.element(find.byType(GamePauseMenu)),
            ),
            onBackToLobby: () async {},
          ),
        ),
      ),
    );

    await tester.tap(find.text(GameHudStrings.settings));
    await tester.pumpAndSettle();
    expect(find.text(GameHudStrings.settingsPlaceholder), findsOneWidget);

    await tester.tap(find.text(GameHudStrings.back));
    await tester.pumpAndSettle();
    expect(find.text(GameHudStrings.pauseTitle), findsOneWidget);
    expect(continued, isFalse);
  });

  testWidgets('Escape continues from the pause menu', (tester) async {
    var continued = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GamePauseMenu(
            onContinue: () => continued = true,
            onSettings: () {},
            onBackToLobby: () async {},
          ),
        ),
      ),
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(continued, isTrue);
  });

  testWidgets('leaving requires confirmation before saving', (tester) async {
    var saveCalls = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GamePauseMenu(
            onContinue: () {},
            onSettings: () {},
            onBackToLobby: () async {
              saveCalls++;
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text(GameHudStrings.backToLobby));
    await tester.pumpAndSettle();
    expect(find.text(GameHudStrings.leaveConfirmation), findsOneWidget);
    expect(saveCalls, 0);

    await tester.tap(find.text(GameHudStrings.stay));
    await tester.pumpAndSettle();
    expect(saveCalls, 0);

    await tester.tap(find.text(GameHudStrings.backToLobby));
    await tester.pumpAndSettle();
    await tester.tap(find.text(GameHudStrings.leave));
    await tester.pumpAndSettle();
    expect(saveCalls, 1);
  });
}
