import 'package:codenect_project/ui/play_again_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a finished player can choose free walk or replay', (
    tester,
  ) async {
    Future<AfterGameChoice?>? choice;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => choice = showPlayAgainDialog(context),
            child: const Text('Start adventure'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Start adventure'));
    await tester.pumpAndSettle();
    expect(find.text('Walk around the town'), findsOneWidget);
    expect(find.text('No more missions. Every door is open.'), findsOneWidget);
    expect(find.text('Play again'), findsOneWidget);
    expect(find.byKey(const ValueKey('after-game-continue')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('after-game-explore')));
    await tester.pumpAndSettle();
    expect(await choice, AfterGameChoice.explore);
  });

  testWidgets('an unfinished replay can be resumed or restarted', (
    tester,
  ) async {
    Future<AfterGameChoice?>? choice;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () =>
                choice = showPlayAgainDialog(context, replayLevel: 3),
            child: const Text('Start adventure'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Start adventure'));
    await tester.pumpAndSettle();
    expect(find.text('Continue my second game'), findsOneWidget);
    expect(find.text('You are on Level 3.'), findsOneWidget);
    expect(find.text('Start again from the beginning'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('after-game-continue')));
    await tester.pumpAndSettle();
    expect(await choice, AfterGameChoice.continuePlaying);
  });
}
