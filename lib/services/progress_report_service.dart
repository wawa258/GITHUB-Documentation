import '../data/building_levels_data.dart';
import '../data/map_object_ids.dart';
import '../models/puzzle_progress.dart';
import 'offline_game_progress_store.dart';
import '../data/points_rules.dart';

enum TaskStatus { done, inProgress, notStarted }

/// One task in the player's progress report.
class ReportRow {
  const ReportRow({
    required this.level,
    required this.task,
    required this.place,
    required this.status,
    required this.score,
    required this.attempts,
    this.wrongAnswers = 0,
  });

  final int level;
  final int task;
  final String place;
  final TaskStatus status;

  /// The score saved by the task screen. Not used for points any more:
  /// see [PointsRules], which works from [wrongAnswers].
  final int score;
  final int attempts;

  /// Wrong answers given in this task (each costs 10 of the level's points).
  final int wrongAnswers;

  String get title => 'Level $level · Task $task';

  /// Whether [query] matches this row (place, level or task), ignoring case.
  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return '$title $place level $level task $task'.toLowerCase().contains(q);
  }
}

/// Totals for the report.
class ReportSummary {
  const ReportSummary(this.rows);

  final List<ReportRow> rows;

  int get done => rows.where((r) => r.status == TaskStatus.done).length;
  int get total => rows.length;
  int get wrongAnswers => rows.fold(0, (sum, r) => sum + r.wrongAnswers);
  int get attempts => rows.fold(0, (sum, r) => sum + r.attempts);

  /// Finished tasks per attempt, as a percentage (0 when nothing was tried).
  int get accuracy => attempts == 0 ? 0 : (done * 100 / attempts).round();

  /// The highest level with every task done.
  int get levelsCompleted {
    var count = 0;
    for (final level in rows.map((r) => r.level).toSet().toList()..sort()) {
      final levelRows = rows.where((r) => r.level == level);
      if (levelRows.every((r) => r.status == TaskStatus.done)) count++;
    }
    return count;
  }
}

/// Builds the player's progress report from the progress saved on the phone.
class ProgressReportService {
  ProgressReportService({OfflineGameProgressStore? store})
    : _store = store ?? OfflineGameProgressStore.instance;

  final OfflineGameProgressStore _store;

  static const _places = {
    MapNames.library: 'Library',
    MapNames.waterStation: 'Water Station',
    MapNames.store: 'Store',
    MapNames.hotel: 'Hotel',
    MapNames.busStation: 'Bus Terminal',
    MapNames.airportTerminal: 'Airport',
  };

  Future<List<ReportRow>> load(String userId) async {
    final s = _store;
    final u = userId;
    final rows = <ReportRow>[];

    void add(int level, String place, List<PuzzleProgress> tasks) {
      for (var i = 0; i < tasks.length; i++) {
        final p = tasks[i];
        rows.add(
          ReportRow(
            level: level,
            task: i + 1,
            place: place,
            status: p.completed
                ? TaskStatus.done
                : p.attempts > 0
                ? TaskStatus.inProgress
                : TaskStatus.notStarted,
            score: p.score,
            attempts: p.attempts,
            wrongAnswers: PointsRules.wrongAnswers(
              attempts: p.attempts,
              completed: p.completed,
              wrongClicks: p.wrongClicks,
            ),
          ),
        );
      }
    }

    add(1, "Mia's Room", [
      await s.loadL1T1(u),
      await s.loadL1T2(u),
      await s.loadL1T3(u),
      await s.loadL1T4(u),
      await s.loadL1T5(u),
    ]);
    add(2, 'School (Attendance)', [
      await s.loadL2T1(u),
      await s.loadL2T2(u),
      await s.loadL2T3(u),
      await s.loadL2T4(u),
      await s.loadL2T5(u),
    ]);
    add(3, 'Clinic', [
      await s.loadL3T1(u),
      await s.loadL3T2(u),
      await s.loadL3T3(u),
      await s.loadL3T4(u),
      await s.loadL3T5(u),
      await s.loadL3T6(u),
    ]);
    add(4, 'School (Grades)', [
      await s.loadL4T1(u),
      await s.loadL4T2(u),
      await s.loadL4T3(u),
      await s.loadL4T4(u),
      await s.loadL4T5(u),
    ]);
    for (final level in buildingLevels) {
      add(level.number, _places[level.mapName] ?? level.managerName, [
        for (final task in level.tasks)
          await s.loadBuildingTask(u, task.puzzle.id),
      ]);
    }
    return rows;
  }
}
