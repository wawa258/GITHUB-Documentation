import 'dart:io';

import 'package:codenect_project/app_display_settings.dart';
import 'package:codenect_project/room_game.dart';
import 'package:codenect_project/ui/map_transition_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:video_player/video_player.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the bus video fills a wide phone screen with no black bars', (
    tester,
  ) async {
    // A 20:9 phone in landscape (wider than the 16:9 video).
    tester.view.physicalSize = const Size(2400, 1080);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final controller = VideoPlayerController.asset(
      'assets/videos/town_bus_night_drive_sound.mp4',
    );
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: FullScreenVideo(controller: controller),
      ),
    );
    final video = tester.getRect(find.byType(VideoPlayer));
    // Covers the whole screen: as wide as it, and taller (edges cropped).
    expect(video.left, lessThanOrEqualTo(0));
    expect(video.right, greaterThanOrEqualTo(2400));
    expect(video.top, lessThanOrEqualTo(0));
    expect(video.bottom, greaterThanOrEqualTo(1080));
    expect(video.width / video.height, closeTo(16 / 9, 0.01));
    expect(
      tester.getSize(find.byKey(const ValueKey('full-screen-video'))),
      const Size(2400, 1080),
    );
  });

  testWidgets('videos go edge to edge, other overlays avoid the notch', (
    tester,
  ) async {
    expect(
      fullScreenOverlays,
      containsAll(['mapTransition', 'endingCutscene']),
    );
    final builders = overlaysInsideSafeArea({
      'mapTransition': (context, game) => const Text('video'),
      'miaDialogue': (context, game) => const Text('talk'),
    });
    final game = RoomGame();
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Column(
            children: [
              builders['mapTransition']!(context, game),
              builders['miaDialogue']!(context, game),
            ],
          ),
        ),
      ),
    );
    expect(
      find.ancestor(of: find.text('video'), matching: find.byType(SafeArea)),
      findsNothing,
    );
    expect(
      find.ancestor(of: find.text('talk'), matching: find.byType(SafeArea)),
      findsOneWidget,
    );
  });

  testWidgets('the bars are hidden at start and again after they come back', (
    tester,
  ) async {
    final calls = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        calls.add(call);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    List<MethodCall> hides() => [
      for (final c in calls)
        if (c.method == 'SystemChrome.setEnabledSystemUIMode') c,
    ];

    await FullScreenKeeper.instance.start();
    expect(hides(), hasLength(1));
    expect(hides().single.arguments, 'SystemUiMode.immersiveSticky');

    // Back from another app (e.g. Google sign-in).
    FullScreenKeeper.instance.didChangeAppLifecycleState(
      AppLifecycleState.resumed,
    );
    await tester.pump(const Duration(seconds: 1));
    expect(hides().length, greaterThanOrEqualTo(2));

    // The system reports the bars visible: they are hidden a moment later.
    final before = hides().length;
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      SystemChannels.platform.name,
      SystemChannels.platform.codec.encodeMethodCall(
        const MethodCall('SystemChrome.systemUIChange', [true]),
      ),
      (_) {},
    );
    await tester.pump(FullScreenKeeper.hideAgainAfter);
    expect(hides().length, before + 1);
  });

  test('Android hides both bars and uses the notch area', () {
    final activity = File(
      'android/app/src/main/kotlin/com/example/codenect_project/MainActivity.kt',
    ).readAsStringSync();
    expect(activity, contains('WindowInsets.Type.statusBars()'));
    expect(activity, contains('WindowInsets.Type.navigationBars()'));
    expect(activity, contains('BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE'));
    expect(activity, contains('LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES'));
    expect(activity, contains('onWindowFocusChanged'));
    for (final styles in [
      'android/app/src/main/res/values/styles.xml',
      'android/app/src/main/res/values-night/styles.xml',
    ]) {
      expect(
        File(styles).readAsStringSync(),
        contains('<item name="android:windowFullscreen">true</item>'),
      );
    }
    expect(
      File('ios/Runner/Info.plist').readAsStringSync(),
      contains('<key>UIStatusBarHidden</key>'),
    );
  });
}
