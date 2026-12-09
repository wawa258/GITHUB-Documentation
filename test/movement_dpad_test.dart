import 'package:codenect_project/ui/hud_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<DpadDirection?> changes;
  final key = GlobalKey<MovementDpadState>();

  Future<Offset> pumpPad(WidgetTester tester) async {
    changes = [];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: MovementDpad(key: key, onChanged: changes.add),
          ),
        ),
      ),
    );
    return tester.getTopLeft(find.byKey(const ValueKey('movement-dpad')));
  }

  // Middle of each arm, from the pad's top-left corner.
  const third = MovementDpad.size / 3;
  const up = Offset(third * 1.5, third * 0.5);
  const down = Offset(third * 1.5, third * 2.5);
  const left = Offset(third * 0.5, third * 1.5);
  const right = Offset(third * 2.5, third * 1.5);

  testWidgets('each arm walks its way and lifting stops', (tester) async {
    final origin = await pumpPad(tester);
    for (final (spot, direction) in [
      (up, DpadDirection.up),
      (down, DpadDirection.down),
      (left, DpadDirection.left),
      (right, DpadDirection.right),
    ]) {
      final finger = await tester.startGesture(origin + spot);
      await tester.pump();
      expect(changes.last, direction);
      expect(key.currentState!.pressed, direction);
      await finger.up();
      await tester.pump();
      expect(changes.last, isNull);
    }
  });

  testWidgets('sliding to another arm changes direction', (tester) async {
    final origin = await pumpPad(tester);
    final finger = await tester.startGesture(origin + up);
    await tester.pump();
    await finger.moveTo(origin + right);
    await tester.pump();
    expect(changes, [DpadDirection.up, DpadDirection.right]);
    // The center is a dead zone.
    await finger.moveTo(
      origin + const Offset(MovementDpad.size / 2, MovementDpad.size / 2),
    );
    await tester.pump();
    expect(changes.last, isNull);
    await finger.up();
  });

  testWidgets('a popup stops walking until the finger lifts', (tester) async {
    final origin = await pumpPad(tester);
    final finger = await tester.startGesture(origin + left);
    await tester.pump();
    key.currentState!.clearMovement();
    expect(changes.last, isNull);

    await finger.moveTo(origin + up);
    await tester.pump();
    expect(changes.last, isNull, reason: 'blocked until released');
    await finger.up();

    final again = await tester.startGesture(origin + up);
    await tester.pump();
    expect(changes.last, DpadDirection.up);
    await again.up();
  });
}
