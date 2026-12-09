import 'dart:ui' as ui;

import 'package:codenect_project/ui/town_map_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('town map shows the player and labelled places', (tester) async {
    tester.view
      ..physicalSize = const Size(1280, 720)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final image = (await tester.runAsync(() {
      final recorder = ui.PictureRecorder();
      Canvas(recorder).drawRect(
        const Rect.fromLTWH(0, 0, 80, 80),
        Paint()..color = const Color(0xFF3C8D3C),
      );
      return recorder.endRecording().toImage(80, 80);
    }))!;
    addTearDown(image.dispose);

    var closed = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TownMapPanel(
            playerName: 'Jun',
            onClose: () => closed++,
            snapshot: TownMapSnapshot(
              image: image,
              mapSize: const Size(1600, 1600),
              player: const Offset(800, 400),
              places: const [
                TownMapPlace('Library', Offset(1236, 1444)),
                TownMapPlace('To Airport', Offset(320, 1600)),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('TOWN MAP'), findsOneWidget);
    expect(find.text('LIBRARY'), findsOneWidget);
    expect(find.text('TO AIRPORT'), findsOneWidget);
    expect(find.bySemanticsLabel('Jun is here'), findsOneWidget);

    // The YOU marker's dot sits on the player's spot on the map.
    final view = tester.getRect(find.byKey(const ValueKey('town-map-image')));
    final marker = tester.getRect(
      find.byKey(const ValueKey('town-map-player')),
    );
    expect(marker.center.dx, closeTo(view.left + view.width * 0.5, 2));
    // Tag (14) + gap (4) + half of the 30 px dot area.
    expect(marker.top + 33, closeTo(view.top + view.height * 0.25, 1));

    // Labels near the bottom edge stay inside the map.
    final airport = tester.getRect(find.text('TO AIRPORT'));
    expect(airport.bottom, lessThanOrEqualTo(view.bottom));

    await tester.tap(find.byKey(const ValueKey('town-map-close')));
    expect(closed, 1);
    await tester.tapAt(const Offset(4, 4));
    expect(closed, 2);
    expect(tester.takeException(), isNull);
  });
}
