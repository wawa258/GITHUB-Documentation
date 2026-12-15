import 'package:codenect_project/models/player_journey.dart';
import 'package:codenect_project/models/student_models.dart';
import 'package:codenect_project/services/admin_repository.dart';
import 'package:codenect_project/web/admin_web_app.dart';

/// Made-up students for the admin website pictures.
class SampleAdmin implements AdminWebBackend, AdminRepository {
  SampleAdmin({required this.signedIn});

  final bool signedIn;

  static const _user = WebUser(uid: 'admin', email: 'admin@example.test');
  // Tasks in each level, as in the game.
  static const _taskCounts = [5, 5, 6, 5, 6, 5, 6, 5, 5, 6];

  static StudentSummary _student(
    String name,
    String fullName,
    String section,
    int levelsDone,
    int tasksNow,
    int wrong,
  ) => StudentSummary(
    userId: name.toLowerCase(),
    characterName: name,
    fullName: fullName,
    section: section,
    email: '${name.toLowerCase()}@example.test',
    reportedLevel: levelsDone + 1,
    updatedAt: DateTime(2026, 12, 14, 9, 20),
    levelsDone: [for (var i = 1; i <= levelsDone; i++) i],
    story: const StudentStory(
      tutorialCompleted: true,
      busRideSeen: true,
      metMia: true,
      lastMap: 'town',
    ),
    journey: PlayerJourney(
      playSeconds: 1500 + levelsDone * 1300,
      sessions: 2 + levelsDone,
      tilesWalked: 400 + levelsDone * 350,
      doorsEntered: 6 + levelsDone * 4,
      peopleTalkedTo: 5 + levelsDone * 5,
      puzzlesOpened: 5 + levelsDone * 5,
      lastMapName: 'town',
      firstPlayedAt: DateTime(2026, 12, 1),
      lastPlayedAt: DateTime(2026, 12, 14),
    ),
    tasks: [
      for (final (i, count) in _taskCounts.indexed)
        for (var t = 1; t <= count; t++)
          TaskResult(
            level: i + 1,
            task: t,
            place: '',
            done: i < levelsDone || (i == levelsDone && t <= tasksNow),
            score: 0,
            attempts: i < levelsDone || (i == levelsDone && t <= tasksNow)
                ? (i == 0 && t <= wrong ? 2 : 1)
                : 0,
            wrongAnswers: i == 0 && t <= wrong ? 1 : 0,
          ),
    ],
  );

  final _students = [
    _student('Lito', 'Lito Ramos', 'IT-1B', 4, 2, 1),
    _student('Bea', 'Bea Santos', 'IT-1A', 3, 1, 2),
    _student('Jun', 'Jun Dela Cruz', 'IT-1A', 2, 3, 0),
    _student('Mika', 'Mika Rivera', 'IT-1A', 1, 2, 1),
    _student('Carlo', 'Carlo Reyes', 'IT-1B', 1, 0, 3),
    _student('Tess', 'Tess Garcia', 'IT-1B', 0, 3, 1),
  ];

  @override
  AdminRepository get admin => this;
  @override
  Stream<WebUser?> userChanges() => Stream.value(signedIn ? _user : null);
  @override
  Future<bool> isAdmin(WebUser user) async => true;
  @override
  Future<void> signIn(String email, String password) async {}
  @override
  Future<void> sendPasswordReset(String email) async {}
  @override
  Future<void> confirmPassword(String password) async {}
  @override
  Future<void> signOut() async {}

  @override
  Future<List<StudentSummary>> students() async => _students;
  @override
  Future<List<ActivityEntry>> activityOf(String uid) async => [
    ActivityEntry(
      userId: uid,
      type: 'level_complete',
      title: 'Level 1 complete!',
      detail: "You finished Mia's House.",
      platform: 'android',
      createdAt: DateTime(2026, 12, 14, 9, 12),
    ),
  ];
  @override
  Future<List<ActivityEntry>> recentActivity({int limit = 200}) =>
      activityOf('mika');
  @override
  Future<List<ProblemReport>> reports() async => [];
  @override
  Future<List<AdminLogEntry>> adminLog() async => [];
  @override
  Future<DateTime?> lastBackupAt() async => DateTime.now();

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}
