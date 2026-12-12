import 'dart:async';

import '../models/player_journey.dart';

/// Counts what the player does during one game session (play time, distance
/// walked, doors, conversations, puzzles) and adds it to their saved
/// [PlayerJourney] every so often and when they leave.
class JourneyTracker {
  JourneyTracker({
    required this._load,
    required this._save,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final Future<PlayerJourney> Function() _load;
  final Future<void> Function(PlayerJourney journey) _save;
  final DateTime Function() _clock;

  /// Counters are written at most this often while playing.
  static const saveEvery = Duration(seconds: 30);

  PlayerJourney _journey = PlayerJourney.initial;
  bool _started = false;
  DateTime? _clockStartedAt;
  Duration _unsavedTime = Duration.zero;
  double _unsavedTiles = 0;
  int _doors = 0;
  int _talks = 0;
  int _puzzles = 0;
  String? _map;
  DateTime? _lastSave;
  Future<void> _saving = Future<void>.value();

  /// The saved journey with this session's counters added.
  PlayerJourney get current => _withUnsaved(_journey);

  bool get started => _started;

  /// Begins a session: counts it and starts the play-time clock.
  Future<void> start() async {
    if (_started) return;
    _started = true;
    try {
      _journey = await _load();
    } on Object {
      _journey = PlayerJourney.initial;
    }
    final now = _clock();
    _journey = _journey.copyWith(
      sessions: _journey.sessions + 1,
      firstPlayedAt: _journey.firstPlayedAt ?? now,
      lastPlayedAt: now,
    );
    _clockStartedAt = now;
    _lastSave = now;
    await _write(_journey);
  }

  /// Stops the play-time clock (app in the background).
  void pauseClock() {
    final started = _clockStartedAt;
    if (started == null) return;
    _unsavedTime += _clock().difference(started);
    _clockStartedAt = null;
  }

  void resumeClock() {
    if (!_started) return;
    _clockStartedAt ??= _clock();
  }

  void walked(double tiles) {
    if (tiles > 0) _unsavedTiles += tiles;
  }

  void enteredDoor() => _doors++;

  void talked() => _talks++;

  void openedPuzzle() => _puzzles++;

  void onMap(String mapName) => _map = mapName;

  /// Saves if the last save was a while ago (called from the game loop).
  void tick() {
    final last = _lastSave;
    if (!_started || last == null) return;
    if (_clock().difference(last) >= saveEvery) unawaited(flush());
  }

  /// Adds this session's counters to the saved journey.
  Future<void> flush() {
    if (!_started) return _saving;
    _saving = _saving.then((_) async {
      final next = _withUnsaved(_journey).copyWith(lastPlayedAt: _clock());
      _clearUnsaved();
      _journey = next;
      await _write(next);
    });
    return _saving;
  }

  /// The last level is done: the game is finished.
  Future<void> finishGame() async {
    if (_journey.gameFinished) return;
    _journey = _journey.copyWith(gameFinishedAt: _clock());
    await flush();
  }

  /// The player boarded the plane and the ending played (or was skipped).
  Future<void> reachedEnding() async {
    _journey = _journey.copyWith(endingWatched: true);
    await flush();
  }

  PlayerJourney _withUnsaved(PlayerJourney journey) {
    var time = _unsavedTime;
    final started = _clockStartedAt;
    if (started != null) time += _clock().difference(started);
    return journey
        .add(
          seconds: time.inSeconds,
          tiles: _unsavedTiles.floor(),
          doors: _doors,
          talks: _talks,
          puzzles: _puzzles,
        )
        .copyWith(lastMapName: _map);
  }

  void _clearUnsaved() {
    final now = _clock();
    var time = _unsavedTime;
    final started = _clockStartedAt;
    if (started != null) {
      time += now.difference(started);
      _clockStartedAt = now;
    }
    // Keep the part of a second / tile not counted yet.
    _unsavedTime = time - Duration(seconds: time.inSeconds);
    _unsavedTiles -= _unsavedTiles.floor();
    _doors = 0;
    _talks = 0;
    _puzzles = 0;
    _lastSave = now;
  }

  Future<void> _write(PlayerJourney journey) async {
    try {
      await _save(journey);
    } on Object {
      // Kept in memory; written with the next save.
    }
  }
}
