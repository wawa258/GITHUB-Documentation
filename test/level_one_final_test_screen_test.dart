import 'package:codenect_project/ui/level_one_final_test_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('file tabs show the supplied source and the program runs tasks', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(926, 441);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(home: LevelOneFinalTestScreen(onExit: () {})),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('main.c'));
    await tester.pumpAndSettle();
    expect(find.textContaining('int main()'), findsOneWidget);

    await tester.tap(find.text('todo.c'));
    await tester.pumpAndSettle();
    expect(find.textContaining('void addTask()'), findsOneWidget);

    await tester.tap(find.text('todo.h'));
    await tester.pumpAndSettle();
    expect(find.textContaining('#define MAX_TASKS 100'), findsOneWidget);

    await tester.tap(find.text('Terminal'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('final-program-run')));
    await tester.pumpAndSettle();

    Future<void> enter(String value) async {
      await tester.enterText(
        find.byKey(const ValueKey('final-program-input')),
        value,
      );
      await tester.tap(find.byKey(const ValueKey('final-program-enter')));
      await tester.pumpAndSettle();
    }

    await enter('1');
    await enter('Buy chalk');
    await enter('1');
    await enter('Grade papers');
    await enter('1');
    await enter('Prepare lessons');
    await enter('3');
    await enter('1');
    await enter('2');

    expect(find.text('[x] Buy chalk'), findsOneWidget);
    expect(find.text('[i] Grade papers'), findsOneWidget);
    expect(find.text('[i] Prepare lessons'), findsOneWidget);
    await enter('4');
    expect(find.text('Goodbye!'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
