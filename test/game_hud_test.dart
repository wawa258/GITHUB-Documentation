import 'dart:ui' as ui;

import 'package:codenect_project/ui/game_hud.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the HUD animates and formats score changes', (tester) async {
    final score = ValueNotifier<int>(0);
    final scoreReady = ValueNotifier<bool>(true);
    final avatarImages = ValueNotifier<List<ui.Image>?>(null);
    final hint = ValueNotifier<String?>('Go to the computer');
    addTearDown(score.dispose);
    addTearDown(scoreReady.dispose);
    addTearDown(avatarImages.dispose);
    addTearDown(hint.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 360,
            height: 100,
            child: GameHud(
              score: score,
              scoreReady: scoreReady,
              avatarImages: avatarImages,
              hint: hint,
            ),
          ),
        ),
      ),
    );

    score.value = 1250;
    await tester.pumpAndSettle();

    expect(find.text('1,250'), findsOneWidget);
    expect(find.text('+1250'), findsOneWidget);
    expect(find.text('Go to the computer'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();
    expect(find.text('+1250'), findsNothing);

    score.value = 1220;
    await tester.pumpAndSettle();
    expect(find.text('1,220'), findsOneWidget);
    expect(find.text('-30'), findsOneWidget);
  });

  testWidgets('the HUD keeps its controls usable at narrow widths', (
    tester,
  ) async {
    final score = ValueNotifier<int>(0);
    final scoreReady = ValueNotifier<bool>(true);
    final avatarImages = ValueNotifier<List<ui.Image>?>(null);
    final hint = ValueNotifier<String?>('A very long objective hint');
    addTearDown(score.dispose);
    addTearDown(scoreReady.dispose);
    addTearDown(avatarImages.dispose);
    addTearDown(hint.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 260,
            height: 100,
            child: GameHud(
              score: score,
              scoreReady: scoreReady,
              avatarImages: avatarImages,
              hint: hint,
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.byIcon(Icons.person), findsOneWidget);
  });
}
