import 'account_service.dart' show ActivityType;
import '../data/building_levels_data.dart';
import '../data/story_progress.dart';
import '../models/game_flow_progress.dart';
import '../models/player_journey.dart';
import 'offline_game_progress_store.dart';
import 'progress_report_service.dart';
import '../data/points_rules.dart';

/// The player's real progress through the game, for the lobby dashboard:
/// current level, points, EXP and which levels are done.
class PlayerStats {
  const PlayerStats({
    required this.levelsDone,
    required this.rows,
    this.journey = PlayerJourney.initial,
    this.flow = GameFlowProgress.initial,
  });

  static const empty = PlayerStats(levelsDone: {}, rows: []);

  /// EXP earned for each finished task.
  static const expPerTask = PointsRules.expPerTask;

  /// Levels whose final step is done (1-10).
  final Set<int> levelsDone;

  /// Every task of the game with its result.
  final List<ReportRow> rows;

  /// Play time, sessions, distance walked, finished game...
  final PlayerJourney journey;

  /// The story so far: tutorial, bus ride, first talk with Mia.
  final GameFlowProgress flow;

  /// The level the player is on: the first one not done yet.
  int get level {
    for (final story in storyLevels) {
      if (!story.available || !levelsDone.contains(story.number)) {
        return story.number;
      }
    }
    return storyLevels.last.number;
  }

  StoryLevel get story => storyLevel(level);

  /// Wrong answers per level.
  Map<int, int> get wrongByLevel {
    final wrong = <int, int>{};
    for (final r in rows) {
      wrong[r.level] = (wrong[r.level] ?? 0) + r.wrongAnswers;
    }
    return wrong;
  }

  int get wrongAnswers => rows.fold(0, (sum, r) => sum + r.wrongAnswers);

  /// Points by [PointsRules]: 100 for the tutorial, and 100 per finished
  /// level minus 10 per wrong answer in it (wrong answers in the level being
  /// played already count).
  int get points => PointsRules.total(
    tutorialDone: flow.tutorialCompleted && !flow.tutorialSkipped,
    levelsDone: levelsDone,
    wrongByLevel: wrongByLevel,
  );

  /// What level [number] adds to the points: up to 100 once finished; while
  /// being played, minus 10 per wrong answer so far (0 when none).
  int levelPoints(int number) => PointsRules.levelValue(
    done: isDone(number),
    wrong: wrongByLevel[number] ?? 0,
  );
  int get tasksDone => rows.where((r) => r.status == TaskStatus.done).length;
  int get totalTasks => rows.length;
  int get exp => tasksDone * expPerTask;

  List<ReportRow> get _levelRows =>
      rows.where((r) => r.level == level).toList();

  /// Tasks done in the current level, out of its tasks.
  int get levelTasksDone =>
      _levelRows.where((r) => r.status == TaskStatus.done).length;
  int get levelTasksTotal => _levelRows.length;

  /// 0-1 progress through the current level.
  double get levelProgress =>
      levelTasksTotal == 0 ? 0 : levelTasksDone / levelTasksTotal;

  bool isDone(int number) => levelsDone.contains(number);

  /// The last level is done and the player flew off: nothing is left to do
  /// but play again or walk around.
  bool get finishedGame =>
      isDone(storyLevels.last.number) && journey.endingWatched;

  /// A game was started: the player has been somewhere or done something.
  bool get started => flow.lastMapName != null || tasksDone > 0;
}

/// Reads [PlayerStats] from the progress saved on the phone (works offline).
class PlayerStatsService {
  PlayerStatsService({OfflineGameProgressStore? store})
    : _store = store ?? OfflineGameProgressStore.instance;

  final OfflineGameProgressStore _store;

  Future<PlayerStats> load(String userId) async {
    final s = _store;
    final rows = await ProgressReportService(store: s).load(userId);
    final done = <int>{
      if ((await s.loadL1T5(userId)).completed) 1,
      if ((await s.loadL2T5(userId)).testCompleted) 2,
      if ((await s.loadL3T6(userId)).testCompleted) 3,
      if ((await s.loadL4T5(userId)).testCompleted) 4,
    };
    for (final level in buildingLevels) {
      final last = await s.loadBuildingTask(userId, level.tasks.last.puzzle.id);
      if (last.testCompleted) done.add(level.number);
    }
    return PlayerStats(
      levelsDone: done,
      rows: rows,
      journey: await s.loadJourney(userId),
      flow: await s.loadGameFlowProgress(userId),
    );
  }
}

/// When the player first reached their current [points], remembered on
/// the phone. Ties on the leaderboard go to whoever got there first.
Future<DateTime> pointsReachedAt(
  OfflineGameProgressStore store,
  String userId,
  int points, {
  DateTime? now,
}) async {
  final key = 'points_reached:$userId';
  final saved = (await store.setting(key))?.split('|');
  if (saved != null && saved.length == 2 && saved[0] == '$points') {
    final millis = int.tryParse(saved[1]);
    if (millis != null) return DateTime.fromMillisecondsSinceEpoch(millis);
  }
  final at = now ?? DateTime.now();
  await store.setSetting(key, '$points|${at.millisecondsSinceEpoch}');
  return at;
}

/// Something worth a notification after the player comes back from the game.
class ProgressEvent {
  const ProgressEvent(this.type, this.title, this.detail);

  final String type;
  final String title;
  final String detail;

  @override
  String toString() => '$type: $title';
}

/// The notifications for what changed between two snapshots: tasks done,
/// points earned (the score log), levels finished and levels unlocked.
List<ProgressEvent> progressEvents(PlayerStats before, PlayerStats after) {
  final events = <ProgressEvent>[];
  final newTasks = after.tasksDone - before.tasksDone;
  if (newTasks > 0) {
    events.add(
      ProgressEvent(
        ActivityType.tasksCompleted,
        newTasks == 1 ? 'Task completed!' : '$newTasks tasks completed!',
        'You have finished ${after.tasksDone} of ${after.totalTasks} tasks. '
        '+${newTasks * PlayerStats.expPerTask} EXP.',
      ),
    );
  }
  final gained = after.points - before.points;
  if (gained != 0) {
    events.add(
      ProgressEvent(
        ActivityType.scoreChanged,
        gained > 0 ? '+$gained points' : '$gained points',
        'Your score went from ${before.points} to ${after.points} points.',
      ),
    );
  }
  final finished = after.levelsDone.difference(before.levelsDone).toList()
    ..sort();
  for (final number in finished) {
    events.add(
      ProgressEvent(
        ActivityType.levelComplete,
        'Level $number complete!',
        'You finished ${storyLevel(number).place}.',
      ),
    );
  }
  if (finished.isNotEmpty && after.level != before.level) {
    final next = after.story;
    if (next.available && !after.levelsDone.contains(next.number)) {
      events.add(
        ProgressEvent(
          ActivityType.levelUnlocked,
          'Level ${next.number} unlocked: ${next.place}',
          next.goHint,
        ),
      );
    }
  }
  return events;
}

/// A notification when the player climbs the class ranks, or null.
ProgressEvent? rankEvent(int? before, int? after, int classSize) {
  if (before == null || after == null || after >= before) return null;
  return ProgressEvent(
    ActivityType.rankUp,
    after == 1 ? 'You are #1 in your class!' : 'New rank: #$after',
    'You moved up from #$before to #$after of $classSize classmates.',
  );
}
