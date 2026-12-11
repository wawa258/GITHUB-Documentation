import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The landscape phone stage the game is designed for.
void setStage(WidgetTester tester) => setScreen(tester, const Size(844, 390));

/// A screen of [size] logical pixels.
void setScreen(WidgetTester tester, Size size) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Pumps a few frames (the animated background never settles).
Future<void> frames(WidgetTester tester, [int count = 6]) async {
  for (var i = 0; i < count; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}
