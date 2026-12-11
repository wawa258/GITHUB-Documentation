import 'package:fake_async/fake_async.dart';
import 'package:codenect_project/services/connection_status.dart';
import 'package:codenect_project/services/game_audio.dart';
import 'package:codenect_project/ui/offline_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('offline notice', () {
    setUp(ConnectionStatus.instance.reset);
    tearDown(ConnectionStatus.instance.reset);

    test('the offline message is announced once per launch', () async {
      final status = ConnectionStatus.instance;
      expect(await status.announceOffline(), isTrue);
      expect(status.offline.value, isTrue);

      // Back online, then offline again: the icon shows it, no new message.
      status.reportOnline();
      expect(status.offline.value, isFalse);
      expect(await status.announceOffline(), isFalse);
      expect(status.offline.value, isTrue);
    });

    test(
      'a failed Firebase call with working internet is not offline',
      () async {
        final status = ConnectionStatus.instance;
        status.probe = () async => true;
        addTearDown(() => status.probe = () async => false);

        status.reportOffline();
        await status.check();
        expect(status.offline.value, isFalse);
        expect(await status.announceOffline(), isFalse);
        expect(status.offline.value, isFalse);
      },
    );

    test('the offline icon goes away by itself when internet returns', () {
      fakeAsync((async) {
        final status = ConnectionStatus.instance;
        var internet = false;
        status.probe = () async => internet;
        addTearDown(() => status.probe = () async => false);

        status.reportOffline();
        async.flushMicrotasks();
        expect(status.offline.value, isTrue);

        internet = true;
        async.elapse(ConnectionStatus.recheckEvery);
        async.flushMicrotasks();
        expect(status.offline.value, isFalse);
      });
    });

    testWidgets('the offline icon shows only while offline', (tester) async {
      ConnectionStatus.instance.probe = () async => false;
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: Center(child: OfflineBadge())),
        ),
      );
      expect(find.text('OFFLINE'), findsNothing);

      ConnectionStatus.instance.reportOffline();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('OFFLINE'), findsOneWidget);
      expect(find.byIcon(Icons.cloud_off), findsOneWidget);

      ConnectionStatus.instance.reportOnline();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('OFFLINE'), findsNothing);
    });
  });

  group('audio and the app lifecycle', () {
    late RecordingAudioBackend speaker;
    late GameAudioLifecycle lifecycle;

    setUp(() {
      GameAudio.instance.reset();
      speaker = RecordingAudioBackend();
      GameAudio.instance.attach(speaker);
      lifecycle = GameAudioLifecycle();
    });
    tearDown(GameAudio.instance.reset);

    test('music stops in the background and comes back on return', () {
      GameAudio.instance.music(MusicTrack.town);
      expect(speaker.playing, MusicTrack.town);

      lifecycle.didChangeAppLifecycleState(AppLifecycleState.inactive);
      expect(speaker.playing, MusicTrack.town, reason: 'a notification shade');

      lifecycle.didChangeAppLifecycleState(AppLifecycleState.hidden);
      lifecycle.didChangeAppLifecycleState(AppLifecycleState.paused);
      expect(speaker.playing, isNull);
      expect(speaker.log.where((e) => e == 'stop'), hasLength(1));

      lifecycle.didChangeAppLifecycleState(AppLifecycleState.resumed);
      expect(speaker.playing, MusicTrack.town);
    });

    test('music stays off on return while a video still plays', () {
      GameAudio.instance
        ..music(MusicTrack.indoor)
        ..suspend('mapTransition');
      lifecycle.didChangeAppLifecycleState(AppLifecycleState.paused);
      lifecycle.didChangeAppLifecycleState(AppLifecycleState.resumed);
      expect(speaker.playing, isNull);

      GameAudio.instance.resume('mapTransition');
      expect(speaker.playing, MusicTrack.indoor);
    });

    test('closing the app stops the music for good', () {
      GameAudio.instance.music(MusicTrack.town);
      lifecycle.didChangeAppLifecycleState(AppLifecycleState.detached);
      lifecycle.didChangeAppLifecycleState(AppLifecycleState.resumed);
      expect(speaker.playing, isNull);
    });
  });
}
