import 'dart:io';

import 'package:codenect_project/create_player_screen.dart';
import 'package:codenect_project/models/student_models.dart';
import 'package:codenect_project/screens/account_pages.dart';
import 'package:codenect_project/screens/leaderboard_page.dart';
import 'package:codenect_project/screens/lobby_section_page.dart';
import 'package:codenect_project/services/account_service.dart';
import 'package:codenect_project/services/game_progress_service.dart';
import 'package:codenect_project/services/offline_game_progress_store.dart';
import 'package:codenect_project/services/player_stats_service.dart';
import 'package:codenect_project/services/progress_report_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:codenect_project/services/progress_cloud_service.dart';

import 'test_helpers.dart';

ReportRow row(
  int level,
  int task, {
  bool done = false,
  int score = 0,
  int wrong = 0,
}) => ReportRow(
  level: level,
  task: task,
  place: 'Place $level',
  status: done ? TaskStatus.done : TaskStatus.notStarted,
  score: score,
  attempts: (done ? 1 : 0) + wrong,
  wrongAnswers: wrong,
);

/// Ranks kept in memory, standing in for Firestore.
class FakeProgressCloud implements ProgressCloud {
  final ranks = <String, LeaderboardEntry>{};
  final uploads = <String, PlayerStats>{};

  @override
  Future<AccountStatus> status(String uid) async => AccountStatus.player;

  @override
  Future<void> uploadProgress(
    String uid, {
    required PlayerConfig player,
    required PlayerStats stats,
    String? email,
  }) async => uploads[uid] = stats;

  @override
  Future<void> uploadLeaderboardEntry(LeaderboardEntry entry) async =>
      ranks[entry.userId] = entry;

  @override
  Future<List<LeaderboardEntry>> leaderboard() async =>
      LeaderboardEntry.ranked(ranks.values);
}

void main() {
  group('player stats', () {
    test('level is the first level not done', () {
      expect(PlayerStats.empty.level, 1);
      final stats = PlayerStats(
        levelsDone: const {1, 2},
        rows: [
          row(1, 1, done: true, score: 30, wrong: 2),
          row(2, 1, done: true, score: 20, wrong: 1),
          row(3, 1, wrong: 4),
          row(3, 2),
        ],
      );
      expect(stats.level, 3);
      // Levels 1 and 2 done: (100 - 2 x 10) + (100 - 1 x 10). Level 3 is
      // being played: its 4 wrong answers already take 40. Tutorial not
      // done.
      expect(stats.points, 130);
      expect(stats.wrongAnswers, 7);
      expect(stats.levelPoints(1), 80);
      expect(stats.levelPoints(3), -40);
      expect(stats.tasksDone, 2);
      expect(stats.exp, 2 * PlayerStats.expPerTask);
      expect(stats.levelTasksTotal, 2);
      expect(stats.levelTasksDone, 0);
    });

    test('finishing a level notifies points, level done and unlock', () {
      final before = PlayerStats(
        levelsDone: const {},
        rows: [row(1, 1, done: true, score: 10), row(1, 2)],
      );
      final after = PlayerStats(
        levelsDone: const {1},
        rows: [
          row(1, 1, done: true, score: 10),
          row(1, 2, done: true, score: 15, wrong: 3),
        ],
      );
      final types = progressEvents(before, after).map((e) => e.type).toList();
      expect(types, [
        ActivityType.tasksCompleted,
        ActivityType.scoreChanged,
        ActivityType.levelComplete,
        ActivityType.levelUnlocked,
      ]);
      final score = progressEvents(
        before,
        after,
      ).firstWhere((e) => e.type == ActivityType.scoreChanged);
      // Level 1 done with 3 wrong answers: 100 - 3 x 10.
      expect(score.title, '+70 points');
      expect(score.detail, contains('from 0 to 70'));
      final unlock = progressEvents(before, after).last;
      expect(unlock.title, startsWith('Level 2 unlocked'));
    });

    test('nothing new means no notifications', () {
      final same = PlayerStats(
        levelsDone: const {1},
        rows: [row(1, 1, done: true, score: 10)],
      );
      expect(progressEvents(same, same), isEmpty);
    });

    test('rank notifications only when moving up', () {
      expect(rankEvent(null, 3, 10), isNull);
      expect(rankEvent(3, 3, 10), isNull);
      expect(rankEvent(2, 4, 10), isNull);
      expect(rankEvent(4, 2, 10)!.title, 'New rank: #2');
      expect(rankEvent(2, 1, 10)!.title, 'You are #1 in your class!');
    });
  });

  group('leaderboard', () {
    const entries = [
      LeaderboardEntry(
        userId: 'a',
        characterName: 'Ana',
        section: 'Rizal',
        points: 40,
        level: 2,
        tasksDone: 6,
        wrongAnswers: 5,
      ),
      LeaderboardEntry(
        userId: 'b',
        characterName: 'Ben',
        section: 'Mabini',
        points: 90,
        level: 3,
        tasksDone: 11,
      ),
      LeaderboardEntry(
        userId: 'c',
        characterName: 'Cy',
        section: 'Rizal',
        points: 40,
        level: 3,
        tasksDone: 8,
        wrongAnswers: 2,
      ),
    ];

    test('ranks by points, then fewer wrong answers', () {
      expect(LeaderboardEntry.ranked(entries).map((e) => e.userId), [
        'b',
        'c',
        'a',
      ]);
      expect(LeaderboardEntry.rankOf('a', entries), 3);
      expect(LeaderboardEntry.rankOf('zz', entries), isNull);
    });

    testWidgets('shows all ranks with a section filter', (tester) async {
      setStage(tester);
      final cloud = FakeProgressCloud();
      for (final e in entries) {
        await cloud.uploadLeaderboardEntry(e);
      }
      await tester.pumpWidget(
        MaterialApp(
          home: LeaderboardPage(userId: 'a', signedIn: true, cloud: cloud),
        ),
      );
      await frames(tester);
      expect(find.text('You are #3 of 3'), findsOneWidget);
      expect(find.text('Ana (you)'), findsOneWidget);
      expect(find.byKey(const ValueKey('rank-b')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('ranks-section-Rizal')));
      await frames(tester);
      expect(find.byKey(const ValueKey('rank-b')), findsNothing);
      expect(find.byKey(const ValueKey('rank-c')), findsOneWidget);
    });

    testWidgets('asks to sign in first', (tester) async {
      setStage(tester);
      await tester.pumpWidget(
        const MaterialApp(home: LeaderboardPage(userId: 'a', signedIn: false)),
      );
      await frames(tester);
      expect(find.text('Ranks need your account'), findsOneWidget);
    });
  });

  testWidgets('wardrobe saves a new look', (tester) async {
    setStage(tester);
    final dir = Directory.systemTemp.createTempSync('codenect_wardrobe');
    addTearDown(() => dir.deleteSync(recursive: true));
    sqfliteFfiInit();
    final store = OfflineGameProgressStore(
      databaseFactory: databaseFactoryFfi,
      databasePath: p.join(dir.path, 'wardrobe.db'),
    );
    addTearDown(store.close);
    final service = _SavingService(store);
    PlayerConfig? saved;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => LobbySectionPage(
                  section: LobbySection.wardrobe,
                  player: const PlayerConfig('Jun', 0, 0, 1, 1, 1),
                  progress: GameProgress.initial,
                  onStartAdventure: () async {},
                  onSignOut: () {},
                  userId: 'juan',
                  account: LobbyAccount(
                    userId: 'juan',
                    email: 'juan@school.ph',
                    service: service,
                    onProfileSaved: (player) => saved = player,
                  ),
                ),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await frames(tester);
    expect(find.text('Current look'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('wardrobe-outfit-2')));
    await tester.tap(find.byKey(const ValueKey('wardrobe-hair-color-0')));
    await frames(tester, 2);
    expect(find.text('Preview: not saved yet'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('profile-save-look')));
    await frames(tester);
    expect(saved?.outfit, 2);
    expect(saved?.hairColor, 0);
    expect(saved?.name, 'Jun');
    expect(service.lastType, ActivityType.lookChanged);
  });

  testWidgets('settings shows real account actions and controls', (
    tester,
  ) async {
    setStage(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: LobbySectionPage(
          section: LobbySection.settings,
          player: const PlayerConfig('Jun', 0, 0, 1, 1, 1),
          progress: GameProgress.initial,
          onStartAdventure: () async {},
          onSignOut: () {},
        ),
      ),
    );
    await frames(tester);
    expect(find.text('How to play'), findsOneWidget);
    expect(find.byKey(const ValueKey('profile-log-out')), findsOneWidget);
    expect(find.text('Music'), findsNothing);
    expect(find.text('Language'), findsNothing);
  });
}

/// Saves profiles without Firestore.
class _SavingService extends AccountService {
  _SavingService(OfflineGameProgressStore store) : super(store: store);

  String? lastType;

  @override
  Future<String?> updateProfile(
    String userId,
    PlayerConfig player, {
    String type = ActivityType.profileUpdated,
    String detail = '',
  }) async {
    lastType = type;
    return null;
  }
}
