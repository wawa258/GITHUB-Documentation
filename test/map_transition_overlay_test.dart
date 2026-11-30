import 'package:codenect_project/ui/map_transition_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a video initialization failure still loads the next map', (
    tester,
  ) async {
    var mapLoads = 0;
    var transitionFinishes = 0;
    var showTransition = true;
    late StateSetter updateParent;
    final reportedErrors = <FlutterErrorDetails>[];
    final previousErrorHandler = FlutterError.onError;
    FlutterError.onError = reportedErrors.add;
    addTearDown(() => FlutterError.onError = previousErrorHandler);

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            updateParent = setState;
            if (!showTransition) return const SizedBox.shrink();
            return MapTransitionOverlay(
              videoPath: 'assets/videos/missing.mp4',
              nextMapName: 'town',
              onVideoFinished: () async {
                mapLoads++;
              },
              onTransitionFinished: () {
                transitionFinishes++;
                updateParent(() => showTransition = false);
              },
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(mapLoads, 1);
    expect(transitionFinishes, 1);
    expect(reportedErrors, hasLength(1));
  });
}
