import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import 'game_audio.dart';

/// [AudioBackend] that plays through the audioplayers plugin.
///
/// - **Music:** one looping player. Its commands run strictly one after
///   another, so a "play" that was still loading can never restart the
///   music after a later "stop" (music kept playing after leaving the game).
/// - **Sound effects:** a fixed set of players, loaded once at start-up and
///   reused. (audioplayers' AudioPool never hands low-latency players back,
///   so it made a new player for every footstep until Android's 32 sound
///   streams ran out: late sounds first, then no sound at all.)
/// - Effects don't take the audio focus, so they never pause the music.
class AudioplayersBackend implements AudioBackend {
  AudioplayersBackend();

  /// Players kept for each effect; sounds that repeat quickly get more.
  /// Kept well under Android's 32 low-latency streams.
  static int copiesOf(Sfx sfx) => switch (sfx) {
    Sfx.step || Sfx.talk => 3,
    Sfx.click => 2,
    _ => 1,
  };

  static bool get _lowLatency =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  final AudioPlayer _music = AudioPlayer(playerId: 'codenect-music');
  final Map<Sfx, List<_EffectPlayer>> _effects = {};
  final Map<Sfx, int> _nextCopy = {};
  Future<void> _musicQueue = Future<void>.value();
  Future<void>? _preloading;
  MusicTrack? _loaded;

  /// Loads the music player and every sound effect (call once at start-up;
  /// it runs in the background).
  Future<void> preload() => _preloading ??= _preload();

  Future<void> _preload() async {
    try {
      await _music.setAudioContext(
        AudioContextConfig(focus: AudioContextConfigFocus.gain).build(),
      );
      await _music.setReleaseMode(ReleaseMode.loop);
    } on Object catch (error) {
      debugPrint('Music player setup failed: $error');
    }
    final effectContext = AudioContextConfig(
      focus: AudioContextConfigFocus.mixWithOthers,
    ).build();
    for (final sfx in Sfx.values) {
      final copies = <_EffectPlayer>[];
      for (var i = 0; i < copiesOf(sfx); i++) {
        final player = _EffectPlayer(
          AudioPlayer(playerId: 'codenect-sfx-${sfx.name}-$i'),
        );
        try {
          await player.load(
            sfx.asset,
            context: effectContext,
            lowLatency: _lowLatency,
          );
          copies.add(player);
        } on Object catch (error) {
          debugPrint('Could not load ${sfx.asset}: $error');
          unawaited(player.dispose());
        }
      }
      _effects[sfx] = copies;
    }
  }

  /// Runs music commands one at a time, in the order they were given.
  Future<void> _inOrder(Future<void> Function() command) {
    final next = _musicQueue.then((_) => command());
    _musicQueue = next.catchError((Object error) {
      debugPrint('Music error: $error');
    });
    return _musicQueue;
  }

  @override
  Future<void> playMusic(MusicTrack track, double volume) => _inOrder(() async {
    await preload();
    await _music.setVolume(volume);
    if (_loaded != track) {
      _loaded = null; // if loading fails, the next call tries again
      await _music.stop();
      await _music.setSource(AssetSource(track.asset));
      _loaded = track;
    }
    await _music.resume();
  });

  @override
  Future<void> setMusicVolume(double volume) =>
      _inOrder(() => _music.setVolume(volume));

  @override
  Future<void> stopMusic() => _inOrder(() async {
    // Paused, not released: the same track continues where it was.
    // Always paused: the reported state can lag just after a start.
    if (_loaded == null) return;
    await _music.pause();
  });

  @override
  Future<void> playSfx(Sfx sfx, double volume) async {
    final copies = _effects[sfx];
    // Still loading at start-up: skip it rather than play it late.
    if (copies == null || copies.isEmpty) return;
    final index = (_nextCopy[sfx] ?? 0) % copies.length;
    _nextCopy[sfx] = index + 1;
    await copies[index].play(volume);
  }
}

/// One preloaded sound-effect player. Its commands run in order so a stop
/// and a replay never cross.
class _EffectPlayer {
  _EffectPlayer(this.player);

  final AudioPlayer player;
  Future<void> _queue = Future<void>.value();

  Future<void> load(
    String asset, {
    required AudioContext context,
    required bool lowLatency,
  }) async {
    await player.setAudioContext(context);
    if (lowLatency) await player.setPlayerMode(PlayerMode.lowLatency);
    await player.setReleaseMode(ReleaseMode.stop);
    await player.setSource(AssetSource(asset));
  }

  double? _volume;
  bool _busy = false;

  /// Plays the sound from the start. If this copy is still starting the
  /// last one, the sound is skipped: a late sound is worse than none, and
  /// a backlog is what made effects lag behind the game.
  Future<void> play(double volume) {
    if (_busy) return Future<void>.value();
    _busy = true;
    final next = _queue.then((_) async {
      await player.stop();
      if (_volume != volume) {
        await player.setVolume(volume);
        _volume = volume;
      }
      await player.resume();
    });
    _queue = next
        .catchError((Object error) {
          debugPrint('Sound effect error: $error');
        })
        .whenComplete(() => _busy = false);
    return _queue;
  }

  Future<void> dispose() => player.dispose();
}
