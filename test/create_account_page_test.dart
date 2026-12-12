import 'package:codenect_project/login_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // The background animates forever, so these use pump, not pumpAndSettle.
  Future<void> open(
    WidgetTester tester,
    Size size, {
    required bool signUp,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: LoginScreen(key: UniqueKey(), initialSignUp: signUp),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('create account has Google and Facebook, and no player name', (
    tester,
  ) async {
    await open(tester, const Size(804, 360), signUp: true);
    expect(find.text('Google'), findsOneWidget);
    expect(find.text('Facebook'), findsOneWidget);
    expect(find.text('PLAYER NAME'), findsNothing);
    expect(find.byType(TextFormField), findsNWidgets(3));
  });

  testWidgets('the whole create account form is on screen on phones', (
    tester,
  ) async {
    for (final size in const [
      Size(568, 320),
      Size(640, 360),
      Size(804, 360),
      Size(1280, 800),
    ]) {
      await open(tester, size, signUp: true);
      expect(tester.takeException(), isNull, reason: '$size');
      final login = find.text('Already a player? Log in');
      if (size.height >= 360) {
        expect(
          tester.getBottomLeft(login).dy,
          lessThan(size.height),
          reason: '$size',
        );
      }
      await tester.ensureVisible(login);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(login);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('PLAYER LOGIN'), findsOneWidget, reason: '$size');
    }
  });
}
