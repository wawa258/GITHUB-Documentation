import 'dart:async';

import 'package:flutter/widgets.dart';

/// Background music loops (assets/audio/music).
enum MusicTrack {
  /// Outdoors: the town, the campus, the airport grounds.
  town('town'),

  /// Inside houses and buildings.
  indoor('indoor'),

  /// While solving a task on the computer or taking a final test.
  puzzle('puzzle');

  const MusicTrack(this.file);
  final String file;

  String get asset => 'audio/music/$file.wav';
}

/// Sound effects (assets/audio/sfx).
enum Sfx {
  step('step', 0.22, Duration(milliseconds: 150)),
  talk('talk', 0.35, Duration(milliseconds: 90)),
  click('click', 0.5, Duration(milliseconds: 40)),
  confirm('confirm', 0.55),
  back('back', 0.5),
  npc('npc', 0.6),
  door('door', 0.7),
  bump('bump', 0.6, Duration(milliseconds: 400)),
  correct('correct', 0.65),
  wrong('wrong', 0.6),
  pick('pick', 0.5),
  drop('drop', 0.5),
  open('open', 0.55),
  taskDone('task_done', 0.7),
  levelDone('level_done', 0.75),
  pause('pause', 0.55);

  const Sfx(this.file, this.volume, [this.minGap = Duration.zero]);
  final String file;
  final double volume;

  /// The same sound isn't repeated closer together than this.
  final Duration minGap;

  String get asset => 'audio/sfx/$file.wav';
}

/// What actually makes the sound. The app attaches an audioplayers backend
/// in `main()`; tests attach a recorder or nothing (silence).
abstract interface class AudioBackend {
  Future<void> playMusic(MusicTrack track, double volume);
  Future<void> setMusicVolume(double volume);
  Future<void> stopMusic();
  Future<void> playSfx(Sfx sfx, double volume);
}

/// Where music/sound on-off is kept between launches.
abstract interface class AudioSettingsStore {
  Future<String?> setting(String key);
  Future<void> setSetting(String key, String value);
}

/// The game's music and sound effects.
///
/// Safe to call from anywhere: with no backend attached (tests, the admin
/// website) nothing plays, and a backend error never reaches the game.
class GameAudio {
  static final GameAudio instance = GameAudio();

  static const musicVolume = 0.45;

  /// Music volume while the pause menu is open.
  static const duckedVolume = 0.15;

  AudioBackend? _backend;
  AudioSettingsStore? _settings;

  /// Music on or off (saved on the device).
  final ValueNotifier<bool> musicOn = ValueNotifier<bool>(true);

  /// Sound effects on or off (saved on the device).
  final ValueNotifier<bool> soundOn = ValueNotifier<bool>(true);

  MusicTrack? _track;
  bool _ducked = false;
  final Set<String> _suspendReasons = {};
  final Map<Sfx, DateTime> _lastPlayed = {};

  /// The track that should be playing (even while music is off).
  MusicTrack? get track => _track;

  bool get hasBackend => _backend != null;

  /// Connects real audio output (done once in `main()`).
  void attach(AudioBackend backend) => _backend = backend;

  void detach() => _backend = null;

  /// Loads the saved on/off settings.
  Future<void> loadSettings(AudioSettingsStore store) async {
    _settings = store;
    try {
      musicOn.value = await store.setting('music_on') != 'false';
      soundOn.value = await store.setting('sound_on') != 'false';
    } on Object catch (error) {
      debugPrint('Could not load audio settings: $error');
    }
  }

  Future<void> setMusicOn(bool on) async {
    musicOn.value = on;
    if (on) {
      _startTrack();
    } else {
      _run(() => _backend?.stopMusic());
    }
    await _save('music_on', on);
  }

  Future<void> setSoundOn(bool on) async {
    soundOn.value = on;
    await _save('sound_on', on);
  }

  Future<void> _save(String key, bool on) async {
    try {
      await _settings?.setSetting(key, '$on');
    } on Object catch (error) {
      debugPrint('Could not save audio settings: $error');
    }
  }

  /// Plays [track] on a loop (nothing changes if it is already playing).
  /// `null` stops the music.
  void music(MusicTrack? track) {
    if (track == _track) return;
    _track = track;
    if (track == null) {
      _run(() => _backend?.stopMusic());
    } else {
      _startTrack();
    }
  }

  void _startTrack() {
    final track = _track;
    if (track == null || !musicOn.value || _suspended) return;
    _run(() => _backend?.playMusic(track, _volume));
  }

  double get _volume => _ducked ? duckedVolume : musicVolume;

  /// Quieter music while a menu is open.
  void duck(bool ducked) {
    if (_ducked == ducked) return;
    _ducked = ducked;
    if (_track != null && musicOn.value && !_suspended) {
      _run(() => _backend?.setMusicVolume(_volume));
    }
  }

  /// Silences the music while a video plays (it has its own sound) or the
  /// app is in the background. Music comes back when every [reason] given
  /// here has been [resume]d.
  void suspend(String reason) {
    final wasSuspended = _suspended;
    _suspendReasons.add(reason);
    if (!wasSuspended) _run(() => _backend?.stopMusic());
  }

  void resume(String reason) {
    if (!_suspendReasons.remove(reason) || _suspended) return;
    _startTrack();
  }

  bool get _suspended => _suspendReasons.isNotEmpty;

  bool get suspended => _suspended;

  /// Plays a sound effect.
  void play(Sfx sfx) {
    if (!soundOn.value || _backend == null) return;
    final now = DateTime.now();
    final last = _lastPlayed[sfx];
    if (last != null && now.difference(last) < sfx.minGap) return;
    _lastPlayed[sfx] = now;
    _run(() => _backend?.playSfx(sfx, sfx.volume));
  }

  void _run(Future<void>? Function() action) {
    if (_backend == null) return;
    try {
      final future = action();
      if (future != null) {
        unawaited(
          future.catchError((Object error) {
            debugPrint('Audio error: $error');
          }),
        );
      }
    } on Object catch (error) {
      debugPrint('Audio error: $error');
    }
  }

  /// Back to the start (tests).
  @visibleForTesting
  void reset() {
    _backend = null;
    _settings = null;
    _track = null;
    _ducked = false;
    _suspendReasons.clear();
    _lastPlayed.clear();
    musicOn.value = true;
    soundOn.value = true;
  }
}

/// Pauses the music while the app is in the background (home button,
/// another app, screen off) on every screen, and stops it for good when the
/// app closes.
class GameAudioLifecycle with WidgetsBindingObserver {
  GameAudioLifecycle({GameAudio? audio}) : _audio = audio ?? GameAudio.instance;

  final GameAudio _audio;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _audio.resume('background');
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        _audio.suspend('background');
      case AppLifecycleState.detached:
        _audio
          ..suspend('background')
          ..music(null);
      case AppLifecycleState.inactive:
        break;
    }
  }
}

/// Remembers what was asked of the audio, for tests.
class RecordingAudioBackend implements AudioBackend {
  final List<String> log = [];
  MusicTrack? playing;

  List<String> get sounds => [
    for (final entry in log)
      if (entry.startsWith('sfx:')) entry.substring(4),
  ];

  @override
  Future<void> playMusic(MusicTrack track, double volume) async {
    playing = track;
    log.add('music:${track.name}');
  }

  @override
  Future<void> setMusicVolume(double volume) async =>
      log.add('volume:${volume.toStringAsFixed(2)}');

  @override
  Future<void> stopMusic() async {
    playing = null;
    log.add('stop');
  }

  @override
  Future<void> playSfx(Sfx sfx, double volume) async =>
      log.add('sfx:${sfx.name}');
}
