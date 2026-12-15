import '../data/story_progress.dart';
import 'player_journey.dart';
import 'record_fields.dart';
import '../services/progress_report_service.dart';
import '../data/points_rules.dart';

/// One task of the game with the player's result.
class TaskResult {
  const TaskResult({
    required this.level,
    required this.task,
    required this.place,
    required this.done,
    required this.score,
    required this.attempts,
    this.wrongAnswers = 0,
  });

  final int level;
  final int task;
  final String place;
  final bool done;

  /// The task screen's own score (older saves). Points use [wrongAnswers].
  final int score;
  final int attempts;
  final int wrongAnswers;

  String get key => '$level-$task';

  Map<String, Object?> toMap() => {
    'level': level,
    'task': task,
    'place': place,
    'done': done,
    'score': score,
    'attempts': attempts,
    'wrongAnswers': wrongAnswers,
  };

  factory TaskResult.fromMap(Map<String, dynamic> data) => TaskResult(
    level: intField(data['level']) ?? 0,
    task: intField(data['task']) ?? 0,
    place: textField(data['place'], max: 80),
    done: data['done'] == true,
    score: intField(data['score']) ?? 0,
    attempts: intField(data['attempts']) ?? 0,
    wrongAnswers: intField(data['wrongAnswers']) ?? 0,
  );

  /// The tasks in a Firestore list, each task once; anything else in the
  /// list is left out.
  static List<TaskResult> listFrom(Object? value) {
    final byKey = <String, TaskResult>{};
    for (final t in value is List ? value : const []) {
      if (t is! Map) continue;
      final task = TaskResult.fromMap(Map<String, dynamic>.from(t));
      byKey.putIfAbsent(task.key, () => task);
    }
    return byKey.values.toList();
  }
}

/// A student as the admin sees them: who they are and their whole progress
/// through the game (every task with its score and tries).
class StudentSummary {
  const StudentSummary({
    required this.userId,
    required this.fullName,
    required this.characterName,
    required this.section,
    required this.tasks,
    this.email = '',
    this.reportedLevel,
    this.updatedAt,
    this.journey = PlayerJourney.initial,
    this.story = const StudentStory(),
    this.levelsDone = const [],
  });

  final String userId;
  final String fullName;
  final String characterName;
  final String section;
  final List<TaskResult> tasks;
  final String email;

  /// The level the game reported (its own rules for "level done").
  final int? reportedLevel;

  /// When the phone last uploaded this progress.
  final DateTime? updatedAt;

  /// Play time, sessions, distance walked, finished game...
  final PlayerJourney journey;

  /// Tutorial, bus ride and first talk with Mia.
  final StudentStory story;

  /// Levels whose final test is passed, as the game reported them.
  final List<int> levelsDone;

  bool get gameFinished => journey.gameFinished;

  int get level => reportedLevel ?? currentLevel;

  int get tasksDone => tasks.where((t) => t.done).length;
  int get totalTasks => tasks.length;
  int get wrongAnswers => tasks.fold(0, (sum, t) => sum + t.wrongAnswers);

  int _wrongIn(int level) => tasks
      .where((t) => t.level == level)
      .fold(0, (sum, t) => sum + t.wrongAnswers);

  /// What [level] adds to the points: up to 100 once finished; while being
  /// played, minus 10 per wrong answer so far.
  int levelPoints(int level) => PointsRules.levelValue(
    done: levelsDone.contains(level),
    wrong: _wrongIn(level),
  );

  /// Points by [PointsRules], as the game counts them.
  int get totalScore => PointsRules.total(
    tutorialDone: story.tutorialCompleted && !story.tutorialSkipped,
    levelsDone: levelsDone.toSet(),
    wrongByLevel: {
      for (final level in {...levelsDone, ...tasks.map((t) => t.level)})
        level: _wrongIn(level),
    },
  );
  int get attempts => tasks.fold(0, (sum, t) => sum + t.attempts);

  /// The first level with a task not done yet (the level they are on).
  int get currentLevel {
    final levels = tasks.map((t) => t.level).toSet().toList()..sort();
    for (final level in levels) {
      if (tasks.where((t) => t.level == level).any((t) => !t.done)) {
        return level;
      }
    }
    return levels.isEmpty ? 1 : levels.last;
  }

  String get currentPlace => storyLevels
      .firstWhere(
        (story) => story.number == level,
        orElse: () => storyLevels.first,
      )
      .place;

  String get displayName => fullName.isNotEmpty
      ? fullName
      : characterName.isNotEmpty
      ? characterName
      // Signed up, but has not made a character yet.
      : 'New player';

  /// Whether [query] matches the student's names or section.
  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return '$fullName $characterName $section $email'.toLowerCase().contains(q);
  }

  /// Built from the student's progress report when the game syncs.
  factory StudentSummary.fromReport({
    required String userId,
    required String fullName,
    required String characterName,
    required String section,
    required List<ReportRow> rows,
    int? level,
  }) => StudentSummary(
    userId: userId,
    reportedLevel: level,
    fullName: fullName,
    characterName: characterName,
    section: section,
    tasks: [
      for (final r in rows)
        TaskResult(
          level: r.level,
          task: r.task,
          place: r.place,
          done: r.status == TaskStatus.done,
          score: r.score,
          attempts: r.attempts,
          wrongAnswers: r.wrongAnswers,
        ),
    ],
  );

  Map<String, Object?> toMap() => {
    'fullName': fullName,
    'characterName': characterName,
    'section': section,
    'tasks': [for (final t in tasks) t.toMap()],
    'currentLevel': level,
    'tasksDone': tasksDone,
    'totalScore': totalScore,
    'levelsDone': levelsDone,
    'journey': journey.toMap(),
    'story': story.toMap(),
  };

  factory StudentSummary.fromMap(
    String userId,
    Map<String, dynamic> data, {
    DateTime? updatedAt,
    String email = '',
  }) => StudentSummary(
    userId: userId,
    fullName: textField(data['fullName']),
    characterName: textField(data['characterName']),
    section: textField(data['section']),
    tasks: TaskResult.listFrom(data['tasks']),
    reportedLevel: intField(data['currentLevel']),
    email: email,
    updatedAt: updatedAt,
    levelsDone: levelNumbers(data['levelsDone']),
    journey: data['journey'] is Map
        ? PlayerJourney.fromMap(
            Map<String, dynamic>.from(data['journey'] as Map),
          )
        : PlayerJourney.initial,
    story: data['story'] is Map
        ? StudentStory.fromMap(Map<String, dynamic>.from(data['story'] as Map))
        : const StudentStory(),
  );
}

/// `[1, 2, 3]` from a Firestore list; anything else is left out.
List<int> levelNumbers(Object? value) =>
    [for (final v in (value is List ? value : const [])) ?intField(v)]..sort();

/// Where a student is in the story outside the tasks.
class StudentStory {
  const StudentStory({
    this.tutorialCompleted = false,
    this.tutorialSkipped = false,
    this.busRideSeen = false,
    this.metMia = false,
    this.lastMap,
  });

  final bool tutorialCompleted;
  final bool tutorialSkipped;
  final bool busRideSeen;
  final bool metMia;
  final String? lastMap;

  Map<String, Object?> toMap() => {
    'tutorialCompleted': tutorialCompleted,
    'tutorialSkipped': tutorialSkipped,
    'busRideSeen': busRideSeen,
    'metMia': metMia,
    'lastMap': lastMap,
  };

  factory StudentStory.fromMap(Map<String, dynamic> data) => StudentStory(
    tutorialCompleted: data['tutorialCompleted'] == true,
    tutorialSkipped: data['tutorialSkipped'] == true,
    busRideSeen: data['busRideSeen'] == true,
    metMia: data['metMia'] == true,
    lastMap: data['lastMap'] is String ? data['lastMap'] as String : null,
  );
}

/// Totals per level over all students, for the admin overview.
class LevelReport {
  const LevelReport({
    required this.level,
    required this.place,
    required this.finished,
    required this.started,
    required this.averageScore,
    required this.hardestTask,
  });

  final int level;
  final String place;

  /// Students with every task of the level done.
  final int finished;

  /// Students with at least one task of the level tried.
  final int started;
  final int averageScore;

  /// The task with the most tries per finish, e.g. "Task 3"; empty if none.
  final String hardestTask;

  static List<LevelReport> forStudents(List<StudentSummary> students) {
    final levels = <int>{
      for (final s in students) ...s.tasks.map((t) => t.level),
    }.toList()..sort();
    return [for (final level in levels) _forLevel(level, students)];
  }

  static LevelReport _forLevel(int level, List<StudentSummary> students) {
    var finished = 0;
    var started = 0;
    var scoreSum = 0;
    var scored = 0;
    final tries = <int, int>{};
    final finishes = <int, int>{};
    var place = '';
    for (final student in students) {
      final tasks = student.tasks.where((t) => t.level == level).toList();
      if (tasks.isEmpty) continue;
      place = tasks.first.place;
      if (tasks.every((t) => t.done)) finished++;
      if (tasks.any((t) => t.attempts > 0 || t.done)) started++;
      // The average is over the students who finished the level (what it
      // gave them); levels still being played are not scored yet.
      if (student.levelsDone.contains(level)) {
        scoreSum += student.levelPoints(level);
        scored++;
      }
      for (final t in tasks) {
        tries[t.task] = (tries[t.task] ?? 0) + t.attempts;
        if (t.done) finishes[t.task] = (finishes[t.task] ?? 0) + 1;
      }
    }
    var hardest = '';
    var worst = 0.0;
    for (final MapEntry(key: task, value: count) in tries.entries) {
      if (count == 0) continue;
      final ratio = count / ((finishes[task] ?? 0) + 1);
      if (ratio > worst) {
        worst = ratio;
        hardest = 'Task $task';
      }
    }
    return LevelReport(
      level: level,
      place: place,
      finished: finished,
      started: started,
      averageScore: scored == 0 ? 0 : (scoreSum / scored).round(),
      hardestTask: hardest,
    );
  }
}

/// A player's line on the leaderboard. Only the character name is shown to
/// other players, never the real name.
class LeaderboardEntry {
  const LeaderboardEntry({
    required this.userId,
    required this.characterName,
    required this.section,
    required this.points,
    required this.level,
    required this.tasksDone,
    this.wrongAnswers = 0,
    this.pointsReachedAt,
  });

  final String userId;
  final String characterName;
  final String section;
  final int points;
  final int level;
  final int tasksDone;

  /// Wrong answers in all tasks: fewer wins a tie on points.
  final int wrongAnswers;

  /// When the player reached [points]: earlier wins a tie.
  final DateTime? pointsReachedAt;

  Map<String, Object?> toMap() => {
    'characterName': characterName,
    'section': section,
    'points': points,
    'level': level,
    'tasksDone': tasksDone,
    'wrongAnswers': wrongAnswers,
    'pointsReachedAt': ?pointsReachedAt?.millisecondsSinceEpoch,
  };

  factory LeaderboardEntry.fromMap(String userId, Map<String, dynamic> d) =>
      LeaderboardEntry(
        userId: userId,
        characterName: textField(d['characterName'], or: 'Player'),
        section: textField(d['section']),
        points: intField(d['points']) ?? 0,
        level: intField(d['level']) ?? 1,
        tasksDone: intField(d['tasksDone']) ?? 0,
        wrongAnswers: intField(d['wrongAnswers']) ?? 0,
        pointsReachedAt: millisField(d['pointsReachedAt']),
      );

  /// Highest points first. A tie goes to fewer wrong answers, then to
  /// whoever reached those points first, then by name.
  static List<LeaderboardEntry> ranked(Iterable<LeaderboardEntry> entries) =>
      entries.toList()..sort((a, b) {
        final byPoints = b.points.compareTo(a.points);
        if (byPoints != 0) return byPoints;
        final byWrong = a.wrongAnswers.compareTo(b.wrongAnswers);
        if (byWrong != 0) return byWrong;
        final aAt = a.pointsReachedAt, bAt = b.pointsReachedAt;
        if (aAt != null && bAt != null && aAt != bAt) return aAt.compareTo(bAt);
        if ((aAt == null) != (bAt == null)) return aAt == null ? 1 : -1;
        return a.characterName.compareTo(b.characterName);
      });

  /// 1-based rank of [userId] in [entries], or null.
  static int? rankOf(String userId, Iterable<LeaderboardEntry> entries) {
    final list = ranked(entries);
    final index = list.indexWhere((e) => e.userId == userId);
    return index < 0 ? null : index + 1;
  }
}
