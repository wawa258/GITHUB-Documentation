import 'dart:async';

import 'package:codenect_project/data/intro_dialogue.dart';
import 'package:codenect_project/ui/intro_dialogue.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('input completes, advances, and finishes dialogue pages', (
    tester,
  ) async {
    var finished = false;
    await tester.pumpWidget(
      MaterialApp(
        home: IntroDialogue(
          pages: const ['First page', 'Second page'],
          onFinished: () => finished = true,
        ),
      ),
    );
    await tester.pump();
    final fade = find.descendant(
      of: find.byType(IntroDialogue),
      matching: find.byType(FadeTransition),
    );
    expect(tester.widget<FadeTransition>(fade).opacity.value, 0);
    await tester.pump(const Duration(milliseconds: kBoxFadeMs + 20));
    expect(tester.widget<FadeTransition>(fade).opacity.value, 1);

    final triangle = find.byType(CustomPaint);
    expect(
      tester
          .widget<Opacity>(
            find.ancestor(of: triangle, matching: find.byType(Opacity)),
          )
          .opacity,
      0,
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(find.text('First page'), findsNWidgets(2));
    expect(find.text('Second page'), findsNothing);
    expect(finished, isFalse);
    expect(
      tester
          .widget<Opacity>(
            find.ancestor(of: triangle, matching: find.byType(Opacity)),
          )
          .opacity,
      1,
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(
      tester
          .widget<Opacity>(
            find.ancestor(of: triangle, matching: find.byType(Opacity)),
          )
          .opacity,
      0,
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(find.text('Second page'), findsOneWidget);

    await tester.tapAt(const Offset(400, 300));
    await tester.pump();
    await tester.tapAt(const Offset(400, 300));
    await tester.pump();
    expect(finished, isFalse);
    await tester.pump(const Duration(milliseconds: kBoxFadeMs + 20));
    expect(finished, isTrue);
  });

  testWidgets('E completes the current page and finishes the final page', (
    tester,
  ) async {
    var finished = false;
    await tester.pumpWidget(
      MaterialApp(
        home: IntroDialogue(
          pages: const ['Only page'],
          onFinished: () => finished = true,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: kBoxFadeMs + 20));

    await tester.sendKeyEvent(LogicalKeyboardKey.keyE);
    await tester.pump();
    expect(finished, isFalse);

    await tester.sendKeyEvent(LogicalKeyboardKey.keyE);
    await tester.pump();
    expect(finished, isFalse);
    await tester.pump(const Duration(milliseconds: kBoxFadeMs + 20));
    expect(finished, isTrue);
  });

  testWidgets('characters type out automatically', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: IntroDialogue(pages: const ['AB'], onFinished: _noOp),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: kBoxFadeMs + 20));

    await tester.pump(const Duration(milliseconds: 29));
    expect(find.text('A'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 29));
    expect(find.text('AB'), findsNWidgets(2));
  });

  test('the opening speaks to the player by name, never PLAYER_01', () {
    final pages = introPagesFor('Ana');
    expect(pages.join(' '), isNot(contains('PLAYER_01')));
    expect(pages[2], startsWith('Ana, you are a young programmer'));
    expect(introPagesFor('  ')[2], startsWith('You are a young programmer'));
    expect(introPagesFor('Ana'), orderedEquals(pages));
  });

  testWidgets('a rebuild with the same lines keeps the current page', (
    tester,
  ) async {
    Widget dialogue() => MaterialApp(
      home: IntroDialogue(pages: introPagesFor('Ana'), onFinished: _noOp),
    );
    await tester.pumpWidget(dialogue());
    await tester.pump(const Duration(milliseconds: kBoxFadeMs + 20));
    await tester.tapAt(const Offset(400, 300));
    await tester.pump();
    await tester.tapAt(const Offset(400, 300));
    await tester.pump();
    expect(find.textContaining('2/'), findsOneWidget);

    await tester.pumpWidget(dialogue());
    await tester.pump();
    expect(find.textContaining('2/'), findsOneWidget);
  });

  testWidgets('dialogue fits a small landscape viewport without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(568, 320);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: IntroDialogue(pages: introPages, onFinished: _noOp),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: kBoxFadeMs + 20));

    for (var index = 0; index < introPages.length; index++) {
      final paragraph = tester.renderObject<RenderParagraph>(
        find.text(introPages[index]).first,
      );
      final textPainter = TextPainter(
        text: paragraph.text,
        textDirection: paragraph.textDirection,
        maxLines: paragraph.maxLines,
      )..layout(maxWidth: paragraph.constraints.maxWidth);
      expect(
        textPainter.computeLineMetrics().length,
        lessThanOrEqualTo(3),
        reason: 'Intro page ${index + 1} should fit within three lines.',
      );
      if (index < introPages.length - 1) {
        await tester.tapAt(const Offset(284, 160));
        await tester.pump();
        await tester.tapAt(const Offset(284, 160));
        await tester.pump();
      }
    }

    expect(tester.takeException(), isNull);
  });

  testWidgets('choice requires an explicit selection and ignores dismissal', (
    tester,
  ) async {
    IntroDialogueChoiceAction? selectedAction;
    await tester.pumpWidget(
      MaterialApp(
        home: IntroDialogueChoice(
          step: tutorialChoiceStep,
          onSelected: (action) async => selectedAction = action,
        ),
      ),
    );
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.tapAt(const Offset(20, 20));
    await tester.pump();
    expect(selectedAction, isNull);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyE);
    await tester.pump();
    expect(selectedAction, IntroDialogueChoiceAction.requestSkip);
  });

  testWidgets('choice options can be tapped and ignore a second activation', (
    tester,
  ) async {
    final selectedActions = <IntroDialogueChoiceAction>[];
    final activation = Completer<void>();
    await tester.pumpWidget(
      MaterialApp(
        home: IntroDialogueChoice(
          step: tutorialChoiceStep,
          onSelected: (action) async {
            selectedActions.add(action);
            await activation.future;
          },
        ),
      ),
    );
    await tester.pump();

    final takeOption = find.text('Take the tutorial');
    await tester.tap(takeOption);
    await tester.tap(takeOption);
    await tester.pump();
    expect(selectedActions, [IntroDialogueChoiceAction.takeTutorial]);
    activation.complete();
    await tester.pump();
  });
}

void _noOp() {}
