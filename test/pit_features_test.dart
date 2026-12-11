import 'dart:async';
import 'dart:io';

import 'package:codenect_project/create_player_screen.dart';
import 'package:codenect_project/models/l1_t1_progress.dart';
import 'package:codenect_project/models/l1_t2_progress.dart';
import 'package:codenect_project/screens/account_pages.dart';
import 'package:codenect_project/screens/lobby_section_page.dart';
import 'package:codenect_project/services/account_service.dart';
import 'package:codenect_project/services/game_progress_service.dart';
import 'package:codenect_project/services/offline_game_progress_store.dart';
import 'package:codenect_project/services/progress_report_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

final _dir = Directory.systemTemp.createTempSync('codenect_pit');
var _count = 0;

OfflineGameProgressStore newStore() => OfflineGameProgressStore(
  databaseFactory: databaseFactoryFfi,
  databasePath: p.join(_dir.path, 'pit${_count++}.db'),
);

void main() {
  setUpAll(sqfliteFfiInit);
  tearDownAll(() => _dir.deleteSync(recursive: true));
  const uid = 'player-1';

  group('activity history and account data', () {
    test('records events newest first and counts unread ones', () async {
      final store = newStore();
      addTearDown(store.close);
      await store.addActivity(
        uid,
        type: ActivityType.signIn,
        title: 'Signed in',
        at: DateTime(2026, 1, 1),
      );
      await store.addActivity(
        uid,
        type: ActivityType.profileUpdated,
        title: 'Profile updated',
        at: DateTime(2026, 1, 2),
      );
      await store.addActivity('someone-else', type: 'x', title: 'Not mine');

      final records = await store.activities(uid);
      expect(records.map((r) => r.title), ['Profile updated', 'Signed in']);
      expect(await store.unreadActivityCount(uid), 2);
      await store.markActivitiesRead(uid);
      expect(await store.unreadActivityCount(uid), 0);
      expect((await store.activities(uid)).every((r) => r.read), isTrue);
    });

    test('the activity history is not part of the cloud game save', () async {
      final store = newStore();
      addTearDown(store.close);
      await store.addActivity(uid, type: 'x', title: 'Signed in');
      expect(
        (await store.exportSave(uid)).keys,
        isNot(contains('activity_log')),
      );
    });

    test(
      'after logging out the phone no longer opens the account offline',
      () async {
        final store = newStore();
        addTearDown(store.close);
        await store.rememberAccount(uid, player: {'name': 'Jun'});
        await store.setSyncedSaveHash(uid, 'abc');
        await store.forgetOfflinePlayer(uid);
        final account = (await store.account(uid))!;
        expect(account.player, isNull);
        expect(account.syncedHash, 'abc', reason: 'sync state is kept');
      },
    );

    test('deleting the account removes everything on this phone', () async {
      final store = newStore();
      addTearDown(store.close);
      await store.rememberAccount(uid, player: {'name': 'Jun'});
      await store.saveL1T1(
        uid,
        const L1T1Progress(completed: true, score: 900),
      );
      await store.addActivity(uid, type: 'x', title: 'Signed in');
      await store.deleteUserData(uid);
      expect(await store.account(uid), isNull);
      expect(await store.exportSave(uid), isEmpty);
      expect(await store.activities(uid), isEmpty);
    });
  });

  group('validation and messages', () {
    test('profile details are checked before saving', () {
      expect(
        validateProfile(name: '', fullName: 'Juan Cruz', section: ''),
        'Enter a character name.',
      );
      expect(
        validateProfile(name: 'Jun', fullName: '', section: ''),
        'Enter your full name.',
      );
      expect(
        validateProfile(name: 'Jun', fullName: 'Juan 123', section: ''),
        'Use letters only in your full name.',
      );
      expect(
        validateProfile(name: 'Jun', fullName: "Ma. Niña O'Neil", section: ''),
        isNull,
      );
      expect(
        validateProfile(name: 'Jun', fullName: 'Juan', section: 'x' * 41),
        'Keep the section under 40 characters.',
      );
    });

    test('screens never show the whole email', () {
      expect(maskEmail('juan.delacruz@gmail.com'), 'ju***@gmail.com');
      expect(maskEmail('a@b.co'), 'a***@b.co');
    });

    test('errors are shown without technical details', () {
      final message = friendlyError(
        StateError('SocketException: secret host 10.0.0.1'),
        action: 'save your profile',
      );
      expect(message, 'Could not save your profile. Please try again.');
      expect(
        friendlyError(TimeoutException('x'), action: 'send your report'),
        contains('Check your internet connection'),
      );
    });

    test('reports need a real description', () async {
      final service = AccountService(store: newStore());
      expect(
        await service.sendReport(
          userId: uid,
          email: null,
          category: reportCategories.first,
          message: 'short',
        ),
        contains('at least 10 characters'),
      );
    });
  });

  group('progress report', () {
    test('lists every task with its status, and sums it up', () async {
      final store = newStore();
      addTearDown(store.close);
      await store.saveL1T1(
        uid,
        const L1T1Progress(completed: true, score: 1000, attempts: 1),
      );
      await store.saveL1T2(uid, const L1T2Progress(attempts: 2));
      final rows = await ProgressReportService(store: store).load(uid);

      expect(rows.where((r) => r.level == 1), hasLength(5));
      expect(rows.where((r) => r.level == 3), hasLength(6));
      expect(rows.map((r) => r.level).toSet(), containsAll([1, 2, 3, 4, 5]));
      expect(rows.first.status, TaskStatus.done);
      expect(rows[1].status, TaskStatus.inProgress);
      expect(rows[2].status, TaskStatus.notStarted);

      final summary = ReportSummary(rows);
      expect(summary.done, 1);
      // L1-T2 was checked twice without the right answer.
      expect(summary.wrongAnswers, 2);
      expect(rows[1].wrongAnswers, 2);
      expect(summary.attempts, 3);
      expect(summary.accuracy, 33);
      expect(rows.first.matches("mia's room"), isTrue);
      expect(rows.first.matches('clinic'), isFalse);
    });

    testWidgets('can be searched and filtered', (tester) async {
      tester.view
        ..physicalSize = const Size(844, 390)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final store = newStore();
      addTearDown(store.close);
      await tester.runAsync(
        () => store.saveL1T1(
          uid,
          const L1T1Progress(completed: true, score: 1000, attempts: 1),
        ),
      );
      final rows = (await tester.runAsync(
        () => ProgressReportService(store: store).load(uid),
      ))!;

      await tester.pumpWidget(
        MaterialApp(
          home: ProgressReportPage(
            userId: uid,
            playerName: 'Juan Dela Cruz',
            service: _FixedReport(rows),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.text('1/${rows.length}'), findsOneWidget);
      expect(find.byKey(const ValueKey('report-row-1-1')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('report-filter-done')));
      await tester.pump();
      expect(find.byKey(const ValueKey('report-row-1-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('report-row-1-2')), findsNothing);

      await tester.tap(find.text('All'));
      await tester.enterText(
        find.byKey(const ValueKey('report-search')),
        'clinic',
      );
      await tester.pump();
      expect(find.byKey(const ValueKey('report-row-1-1')), findsNothing);
      expect(find.byKey(const ValueKey('report-row-3-1')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('lobby profile and notifications', () {
    const player = PlayerConfig(
      'Jun',
      0,
      0,
      1,
      1,
      1,
      fullName: 'Juan Dela Cruz',
      section: 'Grade 10 - Rizal',
    );

    Future<void> pumpSection(
      WidgetTester tester,
      LobbySection section,
      OfflineGameProgressStore store,
    ) async {
      tester.view
        ..physicalSize = const Size(844, 390)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: LobbySectionPage(
            section: section,
            player: player,
            progress: GameProgress.initial,
            onStartAdventure: () async {},
            onSignOut: () {},
            userId: uid,
            account: LobbyAccount(
              userId: uid,
              email: 'juan.delacruz@gmail.com',
              emailVerified: false,
              service: AccountService(store: store),
              onProfileSaved: (_) {},
            ),
          ),
        ),
      );
      for (var i = 0; i < 10; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
      }
    }

    testWidgets('the profile shows the account and its actions', (
      tester,
    ) async {
      final store = newStore();
      addTearDown(store.close);
      await pumpSection(tester, LobbySection.profile, store);

      expect(find.text('Juan Dela Cruz'), findsOneWidget);
      expect(find.text('Grade 10 - Rizal'), findsOneWidget);
      expect(find.text('ju***@gmail.com'), findsOneWidget);
      expect(find.text('EMAIL NOT VERIFIED'), findsOneWidget);
      for (final key in [
        'profile-edit-profile',
        'profile-progress-report',
        'profile-change-password',
        'profile-verify-email',
        'profile-report-a-problem',
        'profile-privacy',
        'profile-log-out',
        'profile-delete-account',
      ]) {
        expect(find.byKey(ValueKey(key)), findsOneWidget, reason: key);
      }
      expect(tester.takeException(), isNull);

      await tester.tap(find.byKey(const ValueKey('profile-log-out')));
      // The background keeps animating, so pump frames instead of settling.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Log out?'), findsOneWidget);
    });

    testWidgets('notifications show the activity history', (tester) async {
      final store = newStore();
      addTearDown(store.close);
      await tester.runAsync(
        () => store.addActivity(
          uid,
          type: ActivityType.tasksCompleted,
          title: 'Task completed!',
          detail: 'You have finished 1 task so far.',
        ),
      );
      await pumpSection(tester, LobbySection.notifications, store);
      expect(find.text('Task completed!'), findsOneWidget);
      expect(find.text('1 NEW'), findsOneWidget);
      expect(
        await tester.runAsync(() => store.unreadActivityCount(uid)),
        0,
        reason: 'opening the inbox marks it read',
      );
    });
  });
}

class _FixedReport extends ProgressReportService {
  _FixedReport(this.rows);

  final List<ReportRow> rows;

  @override
  Future<List<ReportRow>> load(String userId) async => rows;
}
