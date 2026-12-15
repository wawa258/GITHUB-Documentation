import 'record_fields.dart';

/// Everything about how a player moves through the game that isn't a task
/// result: how long and how often they play, how far they walk, the doors
/// they open, the people they talk to, and when they finish the game.
///
/// Saved on the phone (SQLite `player_journey`) and uploaded to Firestore at
/// `users/{uid}.progress.journey` so the admin website can show it.
class PlayerJourney {
  const PlayerJourney({
    this.playSeconds = 0,
    this.sessions = 0,
    this.tilesWalked = 0,
    this.doorsEntered = 0,
    this.peopleTalkedTo = 0,
    this.puzzlesOpened = 0,
    this.lastMapName,
    this.firstPlayedAt,
    this.lastPlayedAt,
    this.gameFinishedAt,
    this.endingWatched = false,
  });

  static const initial = PlayerJourney();

  /// Time spent in the game world, in seconds.
  final int playSeconds;

  /// How many times the game was opened.
  final int sessions;

  /// Distance walked, in map tiles.
  final int tilesWalked;
  final int doorsEntered;

  /// Conversations started with townsfolk, Mia and the managers.
  final int peopleTalkedTo;

  /// Times a task computer or puzzle was opened.
  final int puzzlesOpened;

  /// The map the player was last on.
  final String? lastMapName;
  final DateTime? firstPlayedAt;
  final DateTime? lastPlayedAt;

  /// When Level 10 (the last level) was finished.
  final DateTime? gameFinishedAt;

  /// Whether the player boarded the plane and saw the ending (also when the
  /// video was skipped). From then on the lobby offers to play again or to
  /// walk around freely.
  final bool endingWatched;

  bool get gameFinished => gameFinishedAt != null;

  PlayerJourney copyWith({
    int? playSeconds,
    int? sessions,
    int? tilesWalked,
    int? doorsEntered,
    int? peopleTalkedTo,
    int? puzzlesOpened,
    String? lastMapName,
    DateTime? firstPlayedAt,
    DateTime? lastPlayedAt,
    DateTime? gameFinishedAt,
    bool? endingWatched,
  }) => PlayerJourney(
    playSeconds: playSeconds ?? this.playSeconds,
    sessions: sessions ?? this.sessions,
    tilesWalked: tilesWalked ?? this.tilesWalked,
    doorsEntered: doorsEntered ?? this.doorsEntered,
    peopleTalkedTo: peopleTalkedTo ?? this.peopleTalkedTo,
    puzzlesOpened: puzzlesOpened ?? this.puzzlesOpened,
    lastMapName: lastMapName ?? this.lastMapName,
    firstPlayedAt: firstPlayedAt ?? this.firstPlayedAt,
    lastPlayedAt: lastPlayedAt ?? this.lastPlayedAt,
    gameFinishedAt: gameFinishedAt ?? this.gameFinishedAt,
    endingWatched: endingWatched ?? this.endingWatched,
  );

  /// Adds counters gathered while playing.
  PlayerJourney add({
    int seconds = 0,
    int tiles = 0,
    int doors = 0,
    int talks = 0,
    int puzzles = 0,
  }) => copyWith(
    playSeconds: playSeconds + seconds,
    tilesWalked: tilesWalked + tiles,
    doorsEntered: doorsEntered + doors,
    peopleTalkedTo: peopleTalkedTo + talks,
    puzzlesOpened: puzzlesOpened + puzzles,
  );

  /// The form stored in Firestore (and read back by the admin website).
  Map<String, Object?> toMap() => {
    'playSeconds': playSeconds,
    'sessions': sessions,
    'tilesWalked': tilesWalked,
    'doorsEntered': doorsEntered,
    'peopleTalkedTo': peopleTalkedTo,
    'puzzlesOpened': puzzlesOpened,
    'lastMap': lastMapName,
    'firstPlayedAt': firstPlayedAt?.toUtc().toIso8601String(),
    'lastPlayedAt': lastPlayedAt?.toUtc().toIso8601String(),
    'gameFinished': gameFinished,
    'gameFinishedAt': gameFinishedAt?.toUtc().toIso8601String(),
    'endingWatched': endingWatched,
  };

  factory PlayerJourney.fromMap(Map<String, dynamic> data) {
    int number(String key) => intField(data[key]) ?? 0;
    DateTime? date(String key) {
      final value = data[key];
      return value is String ? DateTime.tryParse(value) : null;
    }

    final lastMap = data['lastMap'];
    return PlayerJourney(
      playSeconds: number('playSeconds'),
      sessions: number('sessions'),
      tilesWalked: number('tilesWalked'),
      doorsEntered: number('doorsEntered'),
      peopleTalkedTo: number('peopleTalkedTo'),
      puzzlesOpened: number('puzzlesOpened'),
      lastMapName: lastMap is String && lastMap.isNotEmpty ? lastMap : null,
      firstPlayedAt: date('firstPlayedAt'),
      lastPlayedAt: date('lastPlayedAt'),
      gameFinishedAt: date('gameFinishedAt'),
      endingWatched: data['endingWatched'] == true,
    );
  }
}

/// "2h 05m", "12m", "45s".
String formatPlayTime(int seconds) {
  if (seconds < 60) return '${seconds}s';
  final hours = seconds ~/ 3600;
  final minutes = (seconds % 3600) ~/ 60;
  if (hours == 0) return '${minutes}m';
  return '${hours}h ${minutes.toString().padLeft(2, '0')}m';
}
