import 'dart:io';

import 'package:codenect_project/create_player_screen.dart' show PlayerConfig;
import 'package:codenect_project/data/ending_cutscene_data.dart';
import 'package:codenect_project/data/map_object_ids.dart';
import 'package:codenect_project/models/game_flow_progress.dart';
import 'package:codenect_project/models/player_journey.dart';
import 'package:codenect_project/room_game.dart';
import 'package:codenect_project/services/game_audio.dart';
import 'package:codenect_project/services/game_state.dart';
import 'package:codenect_project/services/journey_tracker.dart';
import 'package:codenect_project/services/offline_game_progress_store.dart';
import 'package:codenect_project/services/player_stats_service.dart';
import 'package:codenect_project/services/progress_cloud_service.dart';
import 'package:codenect_project/ui/ending_cutscene_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

OfflineGameProgressStore memoryStore() => OfflineGameProgressStore(
  databaseFactory: databaseFactoryFfi,
  databasePath: inMemoryDatabasePath,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(sqfliteFfiInit);

  late RecordingAudioBackend speaker;
  setUp(() {
    GameAudio.instance.reset();
    speaker = RecordingAudioBackend();
    GameAudio.instance.attach(speaker);
  });
  tearDown(GameAudio.instance.reset);

  group('audio files', () {
    test('every music track and sound effect is in the assets', () {
      for (final track in MusicTrack.values) {
        expect(
          File('assets/${track.asset}').existsSync(),
          isTrue,
          reason: track.asset,
        );
      }
      for (final sfx in Sfx.values) {
        expect(
          File('assets/${sfx.asset}').existsSync(),
          isTrue,
          reason: sfx.asset,
        );
      }
      expect(File(endingVideoPath).existsSync(), isTrue);
      expect(File('assets/fonts/PixelifySans.ttf').existsSync(), isTrue);
    });

    test('the audio folders and the font are listed in pubspec.yaml', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      expect(pubspec, contains('- assets/audio/music/'));
      expect(pubspec, contains('- assets/audio/sfx/'));
      expect(pubspec, contains('family: $endingFontFamily'));
      expect(pubspec, contains('audioplayers:'));
    });
  });

  group('GameAudio', () {
    test('plays a track once and switches tracks', () {
      final audio = GameAudio.instance;
      audio.music(MusicTrack.town);
      audio.music(MusicTrack.town);
      audio.music(MusicTrack.indoor);
      audio.music(null);
      expect(speaker.log, ['music:town', 'music:indoor', 'stop']);
    });

    test('music waits until every reason to be quiet is over', () {
      final audio = GameAudio.instance..music(MusicTrack.town);
      audio.suspend('mapTransition');
      audio.suspend('background');
      audio.music(MusicTrack.indoor); // the next map loads during the video
      audio.resume('background');
      expect(speaker.playing, isNull);
      audio.resume('mapTransition');
      expect(speaker.playing, MusicTrack.indoor);
    });

    test('music and sound can be turned off and the choice is saved', () async {
      final store = memoryStore();
      addTearDown(store.close);
      final audio = GameAudio.instance;
      await audio.loadSettings(_StoreSettings(store));
      audio.music(MusicTrack.town);
      await audio.setMusicOn(false);
      await audio.setSoundOn(false);
      audio.play(Sfx.door);
      expect(speaker.sounds, isEmpty);
      expect(speaker.log.last, 'stop');

      // Next launch: still off.
      GameAudio.instance.reset();
      await GameAudio.instance.loadSettings(_StoreSettings(store));
      expect(GameAudio.instance.musicOn.value, isFalse);
      expect(GameAudio.instance.soundOn.value, isFalse);
    });

    test('rapid footsteps are spaced out', () {
      final audio = GameAudio.instance;
      for (var i = 0; i < 5; i++) {
        audio.play(Sfx.step);
      }
      audio.play(Sfx.door);
      expect(speaker.sounds, ['step', 'door']);
    });

    test('the pause menu makes the music quieter', () {
      final audio = GameAudio.instance..music(MusicTrack.town);
      audio.duck(true);
      audio.duck(false);
      expect(speaker.log, [
        'music:town',
        'volume:${GameAudio.duckedVolume.toStringAsFixed(2)}',
        'volume:${GameAudio.musicVolume.toStringAsFixed(2)}',
      ]);
    });

    test('with no speaker attached nothing happens', () {
      GameAudio.instance.detach();
      GameAudio.instance
        ..music(MusicTrack.town)
        ..play(Sfx.door);
      expect(speaker.log, isEmpty);
    });
  });

  group('the game plays sounds', () {
    Future<RoomGame> loadGame(String map, {String user = 'sound'}) async {
      final store = memoryStore();
      addTearDown(store.close);
      final state = GameState(userId: user, store: store);
      await state.saveGameFlowProgress(
        GameFlowProgress(tutorialCompleted: true, lastMapName: map),
      );
      final game = RoomGame(gameState: state, enforceLevelOrder: false);
      for (final name in [
        'miaDialogue',
        'puzzle',
        'doorTransition',
        'mapTransition',
        'endingCutscene',
        'levelTenFinalTest',
      ]) {
        game.overlays.addEntry(name, (context, game) => const SizedBox());
      }
      await game.onLoad();
      return game;
    }

    test('town music outdoors, calmer music indoors', () async {
      expect(RoomGame.musicForMap(MapNames.town), MusicTrack.town);
      expect(RoomGame.musicForMap(MapNames.airport), MusicTrack.town);
      expect(RoomGame.musicForMap(MapNames.library), MusicTrack.indoor);
      expect(RoomGame.musicForMap(MapNames.airportTerminal), MusicTrack.indoor);

      await loadGame(MapNames.library);
      expect(speaker.playing, MusicTrack.indoor);
    });

    test(
      'a computer task plays puzzle music, then the room music again',
      () async {
        final game = await loadGame(MapNames.library);
        game.showOverlay('puzzle');
        expect(speaker.playing, MusicTrack.puzzle);
        expect(speaker.sounds, contains('open'));
        game.closePuzzle();
        expect(speaker.playing, MusicTrack.indoor);
      },
    );

    test('talking, doors and the bus video', () async {
      final game = await loadGame(MapNames.library);
      game.showOverlay('miaDialogue');
      game.hideOverlay('miaDialogue');
      game.showOverlay('doorTransition');
      game.hideOverlay('doorTransition');
      expect(speaker.sounds, containsAllInOrder(['npc', 'door']));

      game.showOverlay('mapTransition');
      expect(speaker.playing, isNull, reason: 'the video has its own sound');
      game.hideOverlay('mapTransition');
      expect(speaker.playing, MusicTrack.indoor);
    });

    test('a locked door bumps', () async {
      final game = await loadGame(MapNames.town);
      final locked = mapTriggerRegistry.firstWhere(
        (t) =>
            t.mapName == MapNames.town &&
            t.action == MapTriggerAction.lockedDoor,
      );
      game.interact(locked.objectId);
      expect(game.lockedDoorMessage.value, isNotNull);
      expect(speaker.sounds, contains('bump'));
    });

    test('finishing a level plays the fanfare', () async {
      final game = await loadGame(MapNames.airportTerminal, user: 'fanfare');
      game.showOverlay('levelTenFinalTest');
      await game.completeLevelTenFinalTest();
      expect(speaker.sounds, contains('levelDone'));
    });
  });

  group('journey', () {
    test('counts sessions, play time, walking, doors and talks', () async {
      var now = DateTime.utc(2026, 12, 1, 8);
      PlayerJourney? saved = const PlayerJourney(sessions: 2, playSeconds: 60);
      final tracker = JourneyTracker(
        load: () async => saved!,
        save: (journey) async => saved = journey,
        clock: () => now,
      );
      await tracker.start();
      expect(saved!.sessions, 3);
      expect(saved!.firstPlayedAt, now);

      now = now.add(const Duration(minutes: 2));
      tracker
        ..walked(3.6)
        ..walked(0.6)
        ..enteredDoor()
        ..talked()
        ..talked()
        ..openedPuzzle()
        ..onMap(MapNames.library);
      await tracker.flush();
      expect(saved!.playSeconds, 60 + 120);
      expect(saved!.tilesWalked, 4);
      expect(saved!.doorsEntered, 1);
      expect(saved!.peopleTalkedTo, 2);
      expect(saved!.puzzlesOpened, 1);
      expect(saved!.lastMapName, MapNames.library);

      // In the background the clock stops.
      tracker.pauseClock();
      now = now.add(const Duration(hours: 1));
      tracker.resumeClock();
      now = now.add(const Duration(seconds: 30));
      await tracker.flush();
      expect(saved!.playSeconds, 60 + 120 + 30);
      expect(saved!.tilesWalked, 4, reason: 'nothing counted twice');

      await tracker.finishGame();
      await tracker.reachedEnding();
      expect(saved!.gameFinishedAt, now);
      expect(saved!.endingWatched, isTrue);
    });

    test('is saved on the phone and part of the cloud save', () async {
      final store = memoryStore();
      addTearDown(store.close);
      final journey = PlayerJourney(
        playSeconds: 3725,
        sessions: 4,
        tilesWalked: 812,
        doorsEntered: 33,
        peopleTalkedTo: 21,
        puzzlesOpened: 54,
        lastMapName: MapNames.airportTerminal,
        firstPlayedAt: DateTime.utc(2026, 11, 1),
        lastPlayedAt: DateTime.utc(2026, 12, 9),
        gameFinishedAt: DateTime.utc(2026, 12, 9, 10),
        endingWatched: true,
      );
      await store.saveJourney('ana', journey);
      final back = await store.loadJourney('ana');
      expect(back.toMap(), journey.toMap());
      expect(PlayerJourney.fromMap(journey.toMap()).toMap(), journey.toMap());

      final save = await store.exportSave('ana');
      expect(save['player_journey'], hasLength(1));
      await store.importSave('ben', save);
      expect((await store.loadJourney('ben')).endingWatched, isTrue);

      expect(formatPlayTime(3725), '1h 02m');
      expect(formatPlayTime(125), '2m');
      expect(formatPlayTime(42), '42s');
    });

    test('goes to Firestore with the progress and back to the admin', () async {
      final store = memoryStore();
      addTearDown(store.close);
      await store.saveGameFlowProgress(
        'ana',
        const GameFlowProgress(
          tutorialCompleted: true,
          busVideoSeen: true,
          introDialogueSeen: true,
          tutorialChoiceMade: true,
          lastMapName: MapNames.town,
        ),
      );
      await store.saveJourney(
        'ana',
        PlayerJourney(
          playSeconds: 900,
          sessions: 2,
          gameFinishedAt: DateTime.utc(2026, 12, 9),
          endingWatched: true,
        ),
      );
      final stats = await PlayerStatsService(store: store).load('ana');
      final doc = progressDocument(stats);
      expect(doc['journey'], isA<Map<String, Object?>>());
      expect((doc['journey']! as Map)['playSeconds'], 900);
      expect(doc['gameFinished'], isTrue);
      expect((doc['story']! as Map)['busRideSeen'], isTrue);
      expect(doc['finalTestsPassed'], 0);

      final student = studentFromUserDoc('ana', {
        'player': const PlayerConfig('Ana', 0, 0, 0, 0, 0).toJson(),
        'progress': doc,
      });
      expect(student.journey.playSeconds, 900);
      expect(student.gameFinished, isTrue);
      expect(student.journey.endingWatched, isTrue);
      expect(student.story.metMia, isTrue);
      expect(student.story.lastMap, MapNames.town);
    });

    test('every save on the phone is announced for the live sync', () async {
      final store = memoryStore();
      addTearDown(store.close);
      final state = GameState(userId: 'live', store: store);
      final heard = <String>[];
      final sub = GameState.progressSaved.listen(heard.add);
      addTearDown(sub.cancel);
      await state.saveGameFlowProgress(GameFlowProgress.initial);
      await Future<void>.delayed(Duration.zero);
      expect(heard, ['live']);
    });
  });

  group('ending', () {
    test('the captions are in order, inside the video, and end on coding', () {
      Duration? last;
      for (final caption in endingCaptions) {
        expect(caption.end, greaterThan(caption.start));
        if (last != null) expect(caption.start, greaterThanOrEqualTo(last));
        last = caption.end;
        // Enough time to type and read it.
        final typing = caption.text.length * 1000 ~/ endingTypingSpeed;
        expect(
          (caption.end - caption.start).inMilliseconds,
          greaterThan(typing + 1500),
          reason: caption.text,
        );
      }
      expect(endingCaptions.last.text, endingLastWords);
      expect(endingLastWords.toLowerCase(), contains('coding'));
      expect(
        endingCaptions.any((c) => c.text.contains('flying')),
        isTrue,
        reason: 'the player says where they go next',
      );
      expect(endingCaptionAt(Duration.zero), isNull);
      final first = endingCaptions.first;
      expect(endingTypedText(first, first.start), '');
      expect(
        endingTypedText(first, first.start + const Duration(seconds: 1)),
        first.text.substring(0, endingTypingSpeed),
      );
    });

    testWidgets('after the video it shows the results and continues', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 360);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var saved = 0;
      var left = false;
      await tester.pumpWidget(
        MaterialApp(
          home: EndingCutsceneOverlay(
            playerName: 'Ana',
            avatarImages: ValueNotifier(null),
            videoPath: 'assets/videos/missing.mp4',
            onEnding: () async {
              saved++;
              return const PlayerStats(
                levelsDone: {1, 2, 3, 4, 5, 6, 7, 8, 9, 10},
                rows: [],
                journey: PlayerJourney(
                  playSeconds: 7500,
                  tilesWalked: 4321,
                  doorsEntered: 37,
                  peopleTalkedTo: 58,
                ),
                flow: GameFlowProgress(tutorialCompleted: true),
              );
            },
            onFinished: () async => left = true,
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 2));
      expect(find.byKey(const ValueKey('ending-the-end')), findsOneWidget);
      expect(find.textContaining('never stop coding'), findsOneWidget);
      expect(find.text('Ana'), findsOneWidget);
      expect(find.textContaining('1,100'), findsOneWidget);
      expect(find.text('10 / 10'), findsOneWidget);
      expect(find.text('2h 05m'), findsOneWidget);
      expect(find.text('4,321 tiles'), findsOneWidget);
      expect(find.text('Level 10'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('ending-continue')));
      await tester.pump();
      expect(saved, 1);
      expect(left, isTrue);
      expect(tester.takeException(), isNull);
    });
  });
}

class _StoreSettings implements AudioSettingsStore {
  _StoreSettings(this.store);
  final OfflineGameProgressStore store;

  @override
  Future<String?> setting(String key) => store.setting(key);

  @override
  Future<void> setSetting(String key, String value) =>
      store.setSetting(key, value);
}
