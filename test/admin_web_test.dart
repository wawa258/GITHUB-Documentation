import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:codenect_project/models/player_journey.dart';
import 'package:codenect_project/models/student_models.dart';
import 'package:codenect_project/screens/admin_website_notice.dart';
import 'package:codenect_project/services/admin_repository.dart';
import 'package:codenect_project/services/player_stats_service.dart';
import 'package:codenect_project/services/progress_cloud_service.dart';
import 'package:codenect_project/services/progress_report_service.dart';
import 'package:codenect_project/web/admin_panel.dart';
import 'package:codenect_project/web/admin_web_app.dart';
import 'package:codenect_project/web/idle_sign_out.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

TaskResult task(int level, int n, {bool done = false, int score = 0}) =>
    TaskResult(
      level: level,
      task: n,
      place: 'Place $level',
      done: done,
      score: score,
      attempts: done ? 2 : 0,
    );

/// Players kept in memory, standing in for Firestore.
class FakeAdminRepository implements AdminRepository {
  final students_ = <String, StudentSummary>{};
  final activity = <String, List<ActivityEntry>>{};
  final reportList = <ProblemReport>[];
  final removed = <String>{};
  final log = <AdminLogEntry>[];
  Map<String, Object?>? restored;

  @override
  Future<List<StudentSummary>> students() async => students_.values.toList();

  @override
  Future<List<ActivityEntry>> activityOf(String uid) async =>
      activity[uid] ?? const [];

  @override
  Future<List<ActivityEntry>> recentActivity({int limit = 200}) async => [
    for (final list in activity.values) ...list,
  ];

  @override
  Future<void> updateStudent(
    String uid, {
    required String characterName,
    required String fullName,
    required String section,
  }) async {
    final s = students_[uid]!;
    students_[uid] = StudentSummary(
      userId: uid,
      characterName: characterName,
      fullName: fullName,
      section: section,
      email: s.email,
      tasks: s.tasks,
      reportedLevel: s.reportedLevel,
    );
  }

  @override
  Future<void> removeStudent(String uid, {String name = ''}) async {
    removed.add(uid);
    log.insert(
      0,
      AdminLogEntry(
        admin: 'admin@school.ph',
        action: AdminAction.removeStudent,
        detail: name,
        at: DateTime(2026, 12, 14, 9, 5),
      ),
    );
    students_.remove(uid);
    activity.remove(uid);
  }

  @override
  Future<List<AdminLogEntry>> adminLog() async => List.of(log);

  @override
  Future<List<ProblemReport>> reports() async => List.of(reportList);

  @override
  Future<void> setReportStatus(String reportId, String status) async {
    final i = reportList.indexWhere((r) => r.id == reportId);
    final r = reportList[i];
    reportList[i] = ProblemReport(
      id: r.id,
      userId: r.userId,
      category: r.category,
      message: r.message,
      status: status,
    );
  }

  @override
  Future<Map<String, Object?>> exportBackup() async => {
    'format': backupFormat,
    'createdAt': '2026-12-10T08:00:00Z',
    'users': {
      for (final s in students_.values)
        s.userId: {
          'profile': {'playerName': s.characterName},
          'activity': {
            'a1': {'title': 'Signed in'},
          },
        },
    },
    'reports': {
      for (final r in reportList) r.id: {'message': r.message},
    },
  };

  @override
  Future<BackupCounts> restoreBackup(Map<String, Object?> backup) async {
    restored = backup;
    return countBackup(backup);
  }

  DateTime? lastBackup;
  BackupCounts? recorded;

  @override
  Future<DateTime?> lastBackupAt() async => lastBackup;

  @override
  Future<void> recordBackup(BackupCounts counts) async {
    recorded = counts;
    lastBackup = DateTime.now();
  }
}

class FakeAdminBackend implements AdminWebBackend {
  final _users = StreamController<WebUser?>.broadcast();
  final admins = <String>{};
  final passwords = <String, String>{};
  @override
  final FakeAdminRepository admin = FakeAdminRepository();

  @override
  Stream<WebUser?> userChanges() async* {
    yield null;
    yield* _users.stream;
  }

  @override
  Future<void> signIn(String email, String password) async {
    if (passwords[email] != password) throw Exception('wrong-password');
    _users.add(WebUser(uid: email.split('@').first, email: email));
  }

  @override
  Future<void> sendPasswordReset(String email) async {}

  @override
  Future<void> confirmPassword(String password) => checkPassword(password);

  @override
  Future<void> signOut() async => _users.add(null);

  @override
  Future<bool> isAdmin(WebUser user) async => admins.contains(user.uid);
}

/// The admin's password in these tests is 'secret12'.
Future<void> checkPassword(String password) async {
  if (password != 'secret12') {
    throw FirebaseAuthException(code: 'invalid-credential');
  }
}

/// Types the password in the open dialog and presses [confirmKey].
Future<void> confirmWith(
  WidgetTester tester,
  String password,
  String confirmKey,
) async {
  await tester.enterText(
    find.byKey(const ValueKey('confirm-password')),
    password,
  );
  await tester.tap(find.byKey(ValueKey(confirmKey)));
  await frames(tester);
}

Future<FakeAdminBackend> signInAsAdmin(WidgetTester tester) async {
  setScreen(tester, const Size(1440, 900));
  final backend = FakeAdminBackend()
    ..passwords['admin@school.ph'] = 'secret12'
    ..admins.add('admin');
  backend.admin.students_.addAll(sampleRepo().students_);
  await tester.pumpWidget(AdminWebApp(backend: backend));
  await frames(tester);
  await tester.enterText(
    find.byKey(const ValueKey('web-email')),
    'admin@school.ph',
  );
  await tester.enterText(
    find.byKey(const ValueKey('web-password')),
    'secret12',
  );
  await tester.tap(find.byKey(const ValueKey('web-submit')));
  await frames(tester);
  expect(find.byType(AdminPanel), findsOneWidget);
  return backend;
}

FakeAdminRepository sampleRepo() {
  final repo = FakeAdminRepository();
  repo.students_['ana'] = StudentSummary(
    userId: 'ana',
    characterName: 'Ana',
    fullName: 'Ana Santos',
    section: 'Rizal',
    email: 'ana@school.ph',
    reportedLevel: 2,
    levelsDone: const [1],
    story: const StudentStory(
      tutorialCompleted: true,
      busRideSeen: true,
      metMia: true,
      lastMap: 'town',
    ),
    journey: PlayerJourney(
      playSeconds: 3725,
      sessions: 3,
      tilesWalked: 640,
      doorsEntered: 12,
      peopleTalkedTo: 9,
      puzzlesOpened: 7,
      lastMapName: 'Airport_inside_map',
      firstPlayedAt: DateTime(2026, 11, 2),
      lastPlayedAt: DateTime(2026, 12, 9),
      gameFinishedAt: DateTime(2026, 12, 9),
      endingWatched: true,
    ),
    tasks: [
      for (var i = 1; i <= 5; i++) task(1, i, done: true, score: 10),
      task(2, 1, done: true, score: 8),
      task(2, 2),
    ],
  );
  repo.students_['ben'] = StudentSummary(
    userId: 'ben',
    characterName: 'Ben',
    fullName: 'Ben Cruz',
    section: 'Mabini',
    reportedLevel: 1,
    tasks: [task(1, 1, done: true, score: 5), task(1, 2)],
  );
  repo.activity['ana'] = [
    ActivityEntry(
      userId: 'ana',
      type: 'level_complete',
      title: 'Level 1 complete!',
      createdAt: DateTime(2026, 12, 9, 10, 30),
    ),
  ];
  repo.reportList.add(
    const ProblemReport(
      id: 'r1',
      userId: 'ben',
      category: 'Bug or crash',
      message: 'The door in level 1 did not open.',
    ),
  );
  return repo;
}

Widget panel(
  FakeAdminRepository repo, {
  DownloadFile? download,
  PickFile? pick,
}) => MaterialApp(
  home: AdminPanel(
    adminEmail: 'admin@school.ph',
    repository: repo,
    onSignOut: () {},
    confirmPassword: checkPassword,
    downloadFile: download ?? (_, _) async {},
    pickFile: pick ?? () async => null,
  ),
);

void main() {
  group('website sign-in', () {
    testWidgets('the admin signs in and sees the admin panel', (tester) async {
      setScreen(tester, const Size(1440, 900));
      final backend = FakeAdminBackend()
        ..passwords['admin@school.ph'] = 'secret12'
        ..admins.add('admin');
      await tester.pumpWidget(AdminWebApp(backend: backend));
      await frames(tester);
      expect(find.byType(AdminSignInPage), findsOneWidget);
      expect(find.text('Teacher sign up'), findsNothing);

      await tester.enterText(find.byKey(const ValueKey('web-email')), 'nope');
      await tester.tap(find.byKey(const ValueKey('web-submit')));
      await frames(tester);
      expect(find.text('Enter a valid email address.'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('web-email')),
        'admin@school.ph',
      );
      await tester.enterText(
        find.byKey(const ValueKey('web-password')),
        'secret12',
      );
      await tester.tap(find.byKey(const ValueKey('web-submit')));
      await frames(tester);
      expect(find.byType(AdminPanel), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a player account cannot open the admin panel', (tester) async {
      setScreen(tester, const Size(1440, 900));
      final backend = FakeAdminBackend()..passwords['ana@school.ph'] = 'pw1234';
      await tester.pumpWidget(AdminWebApp(backend: backend));
      await frames(tester);
      await tester.enterText(
        find.byKey(const ValueKey('web-email')),
        'ana@school.ph',
      );
      await tester.enterText(
        find.byKey(const ValueKey('web-password')),
        'pw1234',
      );
      await tester.tap(find.byKey(const ValueKey('web-submit')));
      await frames(tester);
      expect(find.text('Admin only'), findsOneWidget);
      expect(find.byType(AdminPanel), findsNothing);
    });
  });

  group('idle sign-out', () {
    testWidgets('signs out and closes an open dialog', (tester) async {
      await signInAsAdmin(tester);
      await tester.tap(find.byKey(const ValueKey('nav-students')));
      await frames(tester);
      await tester.tap(find.byKey(const ValueKey('student-ben')));
      await frames(tester);
      await tester.tap(find.byKey(const ValueKey('student-remove')));
      await frames(tester);
      expect(find.byType(AlertDialog), findsOneWidget);

      await tester.pump(adminIdleLimit);
      await frames(tester, 12);
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(AdminPanel), findsNothing);
      expect(find.byType(AdminSignInPage), findsOneWidget);
      expect(
        find.text('You were signed out after 15 minutes without activity.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('mouse and keys keep the admin signed in', (tester) async {
      await signInAsAdmin(tester);
      final almost = adminIdleLimit - const Duration(minutes: 1);
      await tester.pump(almost);
      await tester.tapAt(const Offset(700, 5));
      await tester.pump(almost);
      await tester.sendKeyEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pump(almost);
      expect(find.byType(AdminPanel), findsOneWidget);
      await tester.pump(const Duration(minutes: 1));
      await frames(tester);
      expect(find.byType(AdminSignInPage), findsOneWidget);
    });
  });

  group('admin panel', () {
    testWidgets('shows every student and their whole progress', (tester) async {
      setScreen(tester, const Size(1440, 900));
      await tester.pumpWidget(panel(sampleRepo()));
      await frames(tester);
      expect(find.text('Students per level'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('nav-students')));
      await frames(tester);
      expect(find.byKey(const ValueKey('student-ana')), findsOneWidget);
      expect(find.byKey(const ValueKey('student-ben')), findsOneWidget);

      await tester.enterText(find.byKey(const ValueKey('admin-search')), 'ben');
      await frames(tester);
      expect(find.byKey(const ValueKey('student-ana')), findsNothing);
      await tester.enterText(find.byKey(const ValueKey('admin-search')), '');
      await frames(tester);

      await tester.tap(find.byKey(const ValueKey('student-ana')));
      await frames(tester);
      expect(find.text('Ana Santos'), findsWidgets);
      expect(find.byKey(const ValueKey('task-2-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('level-1')), findsOneWidget);
      expect(find.text('Level 1 complete!'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('shows the journey the game recorded', (tester) async {
      setScreen(tester, const Size(1440, 900));
      await tester.pumpWidget(panel(sampleRepo()));
      await frames(tester);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('stat-finished')),
          matching: find.text('1'),
        ),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('nav-students')));
      await frames(tester);
      await tester.tap(find.byKey(const ValueKey('student-ana')));
      await frames(tester);
      expect(find.byKey(const ValueKey('student-journey')), findsOneWidget);
      String value(String label) =>
          tester.widget<Text>(find.byKey(ValueKey('journey-$label'))).data!;
      expect(value('Play time'), '1h 02m');
      expect(value('Times played'), '3');
      expect(value('Tutorial'), 'Done');
      expect(value('Bus ride to town'), 'Yes');
      expect(value('Met Mia'), 'Yes');
      expect(value('Final tests passed'), '1 / 10');
      expect(value('Last place'), 'Airport terminal');
      expect(value('Tiles walked'), '640');
      expect(value('Finished the game'), '2026-12-09');
      expect(value('Watched the ending'), 'Yes');

      // Ben hasn't finished: "Not yet".
      await tester.tap(find.byKey(const ValueKey('student-back')));
      await frames(tester);
      await tester.tap(find.byKey(const ValueKey('student-ben')));
      await frames(tester);
      expect(value('Finished the game'), 'Not yet');
      expect(value('Play time'), '0s');
      expect(tester.takeException(), isNull);
    });

    testWidgets('edits and removes a student', (tester) async {
      setScreen(tester, const Size(1440, 900));
      final repo = sampleRepo();
      await tester.pumpWidget(panel(repo));
      await frames(tester);
      await tester.tap(find.byKey(const ValueKey('nav-students')));
      await frames(tester);
      await tester.tap(find.byKey(const ValueKey('student-ben')));
      await frames(tester);

      await tester.tap(find.byKey(const ValueKey('student-edit')));
      await frames(tester);
      await tester.enterText(
        find.byKey(const ValueKey('edit-section')),
        'Bonifacio',
      );
      await tester.tap(find.byKey(const ValueKey('edit-save')));
      await frames(tester);
      expect(repo.students_['ben']!.section, 'Bonifacio');

      await tester.tap(find.byKey(const ValueKey('student-remove')));
      await frames(tester);
      // Nothing happens without the right password.
      await confirmWith(tester, '', 'remove-student-confirm');
      expect(find.text('Enter your password.'), findsOneWidget);
      await confirmWith(tester, 'guess', 'remove-student-confirm');
      expect(find.text('That password is not correct.'), findsOneWidget);
      expect(repo.removed, isEmpty);
      await confirmWith(tester, 'secret12', 'remove-student-confirm');
      expect(repo.removed, {'ben'});
      expect(find.byKey(const ValueKey('student-ben')), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('shows which admin did what', (tester) async {
      setScreen(tester, const Size(1440, 900));
      final repo = sampleRepo();
      await repo.removeStudent('ben', name: 'Ben Cruz');
      await tester.pumpWidget(panel(repo));
      await frames(tester);
      await tester.tap(find.byKey(const ValueKey('nav-activity')));
      await frames(tester);
      await tester.tap(find.byKey(const ValueKey('activity-admin')));
      await frames(tester);
      final row = find.byKey(const ValueKey('admin-log-0'));
      for (final text in [
        'admin@school.ph',
        'Removed a student',
        'Ben Cruz',
        '09:05',
      ]) {
        expect(
          find.descendant(of: row, matching: find.text(text)),
          findsOneWidget,
        );
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('reviews activity and handles reports', (tester) async {
      setScreen(tester, const Size(1440, 900));
      final repo = sampleRepo();
      await tester.pumpWidget(panel(repo));
      await frames(tester);
      await tester.tap(find.byKey(const ValueKey('nav-activity')));
      await frames(tester);
      expect(find.text('Level 1 complete!'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('activity-signins')));
      await frames(tester);
      expect(find.text('Level 1 complete!'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('nav-reports')));
      await frames(tester);
      await tester.tap(find.byKey(const ValueKey('done-r1')));
      await frames(tester);
      expect(repo.reportList.single.isDone, isTrue);
      expect(find.byKey(const ValueKey('report-r1')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('reports-all')));
      await frames(tester);
      expect(find.byKey(const ValueKey('report-r1')), findsOneWidget);
    });

    testWidgets('downloads and restores a backup', (tester) async {
      setScreen(tester, const Size(1440, 900));
      final repo = sampleRepo();
      String? savedName;
      String? savedText;
      await tester.pumpWidget(
        panel(
          repo,
          download: (name, text) async {
            savedName = name;
            savedText = text;
          },
          pick: () async => savedText,
        ),
      );
      await frames(tester);
      await tester.tap(find.byKey(const ValueKey('nav-backup')));
      await frames(tester);
      await tester.tap(find.byKey(const ValueKey('backup-download')));
      await frames(tester);
      expect(savedName, startsWith('codenect-backup-'));
      expect(jsonDecode(savedText!)['format'], backupFormat);

      await tester.tap(find.byKey(const ValueKey('backup-restore')));
      await frames(tester);
      await confirmWith(tester, 'guess', 'restore-confirm');
      expect(repo.restored, isNull);
      await confirmWith(tester, 'secret12', 'restore-confirm');
      expect(repo.restored?['format'], backupFormat);
      expect(tester.takeException(), isNull);
    });

    testWidgets('reminds the admin when a backup is due', (tester) async {
      setScreen(tester, const Size(1440, 900));
      final repo = sampleRepo();
      await tester.pumpWidget(panel(repo, download: (_, _) async {}));
      await frames(tester);
      expect(find.byKey(const ValueKey('backup-reminder')), findsOneWidget);
      expect(find.text('No backup has been made yet.'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('backup-now')));
      await frames(tester);
      expect(find.text('Last backup: never'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('backup-download')));
      await frames(tester);
      expect(repo.recorded?.students, repo.students_.length);
      expect(
        (tester.widget(find.byKey(const ValueKey('backup-last'))) as Text).data,
        endsWith('(today)'),
      );

      await tester.tap(find.byKey(const ValueKey('nav-overview')));
      await frames(tester);
      expect(find.byKey(const ValueKey('backup-reminder')), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('shows no reminder after a recent backup', (tester) async {
      setScreen(tester, const Size(1440, 900));
      final repo = sampleRepo()
        ..lastBackup = DateTime.now().subtract(const Duration(days: 2));
      await tester.pumpWidget(panel(repo));
      await frames(tester);
      expect(find.byKey(const ValueKey('backup-reminder')), findsNothing);
    });

    testWidgets('fits a big screen and a small window', (tester) async {
      for (final size in const [Size(1920, 1080), Size(820, 700)]) {
        setScreen(tester, size);
        await tester.pumpWidget(panel(sampleRepo()));
        await frames(tester);
        expect(tester.takeException(), isNull);
      }
      await tester.tap(find.byTooltip('Menu'));
      await frames(tester);
      await tester.tap(find.byKey(const ValueKey('nav-students')));
      await frames(tester);
      expect(find.byKey(const ValueKey('student-ana')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('broken records from a modified app', () {
    final junk = <Object?>[
      'text',
      7,
      double.nan,
      double.infinity,
      true,
      const ['x'],
      const {'a': 1},
      null,
    ];

    test('never stop students, activity, reports or ranks', () {
      final good = {
        'player': {'name': 'Ana', 'fullName': 'Ana Santos', 'section': 'A'},
        'playerName': 'Ana',
        'email': 'ana@school.ph',
        'progress': {
          'level': 2,
          'tasks': [
            {'level': 1, 'task': 1, 'done': true},
          ],
          'levelsDone': [1],
          'journey': {'playSeconds': 5, 'lastPlayedAt': '2026-12-01'},
          'story': {'lastMap': 'town'},
          'updatedAt': Timestamp.now(),
        },
      };
      for (final bad in junk) {
        for (final key in good.keys) {
          final s = studentFromUserDoc('u', {...good, key: bad});
          expect([s.level, s.totalScore, s.currentPlace], hasLength(3));
        }
        for (final group in ['player', 'progress']) {
          final fields = good[group] as Map<String, Object>;
          for (final key in fields.keys) {
            final s = studentFromUserDoc('u', {
              ...good,
              group: {...fields, key: bad},
            });
            expect([s.level, s.totalScore, s.displayName], hasLength(3));
          }
        }
        final allBad = {
          for (final key in [
            'level', 'task', 'place', 'score', 'attempts', 'wrongAnswers', //
            'playSeconds', 'sessions', 'lastMap', 'firstPlayedAt',
            'userId', 'email', 'category', 'message', 'platform', 'status',
            'type', 'title', 'detail', 'createdAt', 'characterName', 'section',
            'points', 'tasksDone', 'pointsReachedAt',
          ])
            key: bad,
        };
        studentFromUserDoc('u', {
          'player': allBad,
          'progress': {
            'tasks': [allBad, bad],
            'levelsDone': [bad],
            'journey': allBad,
            'story': allBad,
          },
        });
        ActivityEntry.fromMap('u', allBad);
        ProblemReport.fromMap('r', allBad);
        LeaderboardEntry.fromMap('u', allBad);
        // Backups hold them too.
        jsonEncode(toBackupValue(allBad));
      }
      expect(
        LeaderboardEntry.fromMap('u', {
          'pointsReachedAt': 9e17,
        }).pointsReachedAt,
        isNull,
      );
    });

    test('values JSON cannot hold do not stop a backup', () {
      final text = jsonEncode(
        toBackupValue({
          'blob': Blob(Uint8List(3)),
          'nan': double.nan,
          'name': 'Ana',
        }),
      );
      expect(jsonDecode(text), containsPair('name', 'Ana'));
      // Look-alikes of the backup format's own markers.
      for (final fake in [
        {'__time': 'never'},
        {
          '__geo': ['x'],
        },
        {
          '__geo': [900, 900],
        },
      ]) {
        expect(fromBackupValue(fake), fake);
      }
    });

    testWidgets('a student with the same task twice still opens', (
      tester,
    ) async {
      setScreen(tester, const Size(1440, 900));
      final repo = sampleRepo();
      const t = {'level': 1, 'task': 1, 'done': true};
      repo.students_['bad'] = studentFromUserDoc('bad', {
        'player': {'name': 'Bad', 'fullName': 5},
        'progress': {
          'level': 'two',
          'tasks': [t, t, 'x'],
        },
      });
      await tester.pumpWidget(panel(repo));
      await frames(tester);
      await tester.tap(find.byKey(const ValueKey('nav-students')));
      await frames(tester);
      await tester.tap(find.byKey(const ValueKey('student-bad')));
      await frames(tester);
      expect(find.byKey(const ValueKey('task-1-1')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('data', () {
    test('a backup is due after a week', () {
      final now = DateTime(2026, 12, 10, 9);
      expect(backupOverdue(null, now), isTrue);
      expect(backupOverdue(DateTime(2026, 12, 8), now), isFalse);
      expect(backupOverdue(DateTime(2026, 12, 3, 9), now), isTrue);
      expect(backupAge(DateTime(2026, 12, 10, 1), now), 'today');
      expect(backupAge(DateTime(2026, 12, 9, 23), now), 'yesterday');
      expect(backupAge(DateTime(2026, 12, 1), now), '9 days ago');
    });

    test('backup values keep timestamps', () {
      final at = Timestamp.fromDate(DateTime.utc(2026, 12, 10, 8));
      final json = jsonEncode(toBackupValue({'createdAt': at, 'n': 3}));
      final back = fromBackupValue(jsonDecode(json)) as Map;
      expect(back['createdAt'], at);
      expect(back['n'], 3);
      expect(
        () => countBackup({'format': 'other'}),
        throwsA(isA<FormatException>()),
      );
    });

    test('progress is stored in a readable form and read back', () {
      final stats = PlayerStats(
        levelsDone: const {1},
        rows: [
          for (var i = 1; i <= 5; i++)
            ReportRow(
              level: 1,
              task: i,
              place: "Mia's House",
              status: TaskStatus.done,
              score: 10,
              attempts: 1,
            ),
          const ReportRow(
            level: 2,
            task: 1,
            place: 'Campus',
            status: TaskStatus.inProgress,
            score: 0,
            attempts: 3,
            wrongAnswers: 3,
          ),
        ],
      );
      final doc = progressDocument(stats);
      expect(doc['level'], 2);
      // Level 1 done with no wrong answers (100); level 2 being played with
      // 3 wrong answers (-30); the tutorial is not done.
      expect(doc['points'], 70);
      expect(doc['maxPoints'], 1100);
      // Level 2's task was checked 3 times without the right answer.
      expect(doc['wrongAnswers'], 3);
      expect(((doc['levels'] as Map)['1'] as Map)['score'], 100);
      expect(doc['tasksDone'], 5);
      expect(doc['levelsDone'], [1]);
      final levels = doc['levels'] as Map;
      expect((levels['1'] as Map)['done'], isTrue);
      expect((levels['2'] as Map)['tasksDone'], 0);

      final student = studentFromUserDoc('ana', {
        'player': {'name': 'Ana', 'fullName': 'Ana Santos', 'section': 'Rizal'},
        'email': 'ana@school.ph',
        'progress': doc,
      });
      expect(student.characterName, 'Ana');
      expect(student.level, 2);
      // The admin counts exactly what the phone counts.
      expect(student.totalScore, doc['points']);
      expect(student.levelPoints(1), 100);
      expect(student.levelPoints(2), -30);
      expect(student.wrongAnswers, 3);
      expect(student.tasks, hasLength(6));
    });
  });

  testWidgets('the admin account on a phone is sent to the website', (
    tester,
  ) async {
    setStage(tester);
    await tester.pumpWidget(
      MaterialApp(home: AdminWebsiteNotice(onSignOut: () {})),
    );
    await frames(tester, 2);
    expect(find.text(adminWebsiteUrl), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
