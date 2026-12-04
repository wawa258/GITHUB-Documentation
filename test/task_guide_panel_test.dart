import 'package:codenect_project/models/task_guide_entry.dart';
import 'package:codenect_project/ui/task_guide_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('task guide shows progress and can be closed', (tester) async {
    var closed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 300,
            height: 520,
            child: TaskGuidePanel(
              entries: const [
                TaskGuideEntry(
                  title: 'Task 1 · Set up the task list',
                  description: 'Task complete.',
                  status: TaskGuideStatus.complete,
                ),
                TaskGuideEntry(
                  title: 'Task 2 · Add a task',
                  description: 'Talk to Mia to get started.',
                  status: TaskGuideStatus.active,
                ),
                TaskGuideEntry(
                  title: 'Task 3 · View the task list',
                  description: 'Complete the previous task to unlock this one.',
                  status: TaskGuideStatus.locked,
                ),
              ],
              controlsHint: 'Move with WASD or the joystick.',
              onClose: () => closed = true,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Your tasks'), findsOneWidget);
    expect(find.text('COMPLETED'), findsOneWidget);
    expect(find.text('IN PROGRESS'), findsOneWidget);
    expect(find.text('Task 2 · Add a task'), findsOneWidget);
    await tester.tap(find.byTooltip('Hide task guide'));
    expect(closed, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('task guide scrolls on short screens without overflow', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 260,
            height: 220,
            child: TaskGuidePanel(
              entries: const [
                TaskGuideEntry(
                  title: 'Task 1 · Set up the task list',
                  description: 'Task complete.',
                  status: TaskGuideStatus.complete,
                ),
                TaskGuideEntry(
                  title: 'Task 2 · Add a task',
                  description: 'Talk to Mia, then go to the PC and complete the code puzzle.',
                  status: TaskGuideStatus.active,
                ),
                TaskGuideEntry(
                  title: 'Task 3 · View the task list',
                  description: 'Complete the previous task to unlock this one.',
                  status: TaskGuideStatus.locked,
                ),
              ],
              controlsHint: 'Move with the joystick and tap INTERACT.',
              onClose: () {},
            ),
          ),
        ),
      ),
    );

    await tester.drag(find.byType(ListView), const Offset(0, -160));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('compact journal keeps the active task visible', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 300,
            height: 158,
            child: TaskGuidePanel(
              entries: const [
                TaskGuideEntry(
                  title: 'Task 1 · Completed task',
                  description: 'Done.',
                  status: TaskGuideStatus.complete,
                ),
                TaskGuideEntry(
                  title: 'Task 2 · Another completed task',
                  description: 'Done.',
                  status: TaskGuideStatus.complete,
                ),
                TaskGuideEntry(
                  title: 'Task 3 · Current task',
                  description: 'Talk to Mia to get started.',
                  status: TaskGuideStatus.active,
                ),
              ],
              controlsHint: 'Move with the joystick.',
              onClose: () {},
            ),
          ),
        ),
      ),
    );

    final panelRect = tester.getRect(find.byType(TaskGuidePanel));
    final titleRect = tester.getRect(find.text('Task 3 · Current task'));
    final descriptionRect = tester.getRect(
      find.text('Talk to Mia to get started.'),
    );

    expect(titleRect.top, greaterThanOrEqualTo(panelRect.top));
    expect(titleRect.bottom, lessThanOrEqualTo(panelRect.bottom));
    expect(descriptionRect.top, greaterThanOrEqualTo(panelRect.top));
    expect(descriptionRect.bottom, lessThanOrEqualTo(panelRect.bottom));
    expect(tester.takeException(), isNull);
  });
}
