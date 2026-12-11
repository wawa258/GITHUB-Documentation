import 'package:cloud_firestore/cloud_firestore.dart';

import '../create_player_screen.dart' show PlayerConfig;
import '../data/story_progress.dart';
import '../models/player_journey.dart';
import '../models/student_models.dart';
import 'player_stats_service.dart';
import 'progress_report_service.dart';
import '../data/points_rules.dart';

/// What the server says about an account when it signs in on a phone.
enum AccountStatus {
  /// A normal player.
  player,

  /// The Codenect administrator: uses the website, not the game.
  admin,

  /// Removed by the administrator: may not sign in any more.
  removed,
}

/// The player's progress as it is stored in Firebase at
/// `users/{uid}.progress`, in a form that is easy to read in the Firebase
/// console and on the admin website.
Map<String, Object?> progressDocument(PlayerStats stats) {
  final byLevel = <int, List<ReportRow>>{};
  for (final row in stats.rows) {
    (byLevel[row.level] ??= []).add(row);
  }
  return {
    'level': stats.level,
    'place': stats.story.place,
    'points': stats.points,
    'maxPoints': PointsRules.maxPoints,
    'wrongAnswers': stats.wrongAnswers,
    'exp': stats.exp,
    'tasksDone': stats.tasksDone,
    'totalTasks': stats.totalTasks,
    'levelsDone': stats.levelsDone.toList()..sort(),
    'finalTestsPassed': stats.levelsDone.length,
    'gameFinished': stats.journey.gameFinished,
    'journey': stats.journey.toMap(),
    'story': {
      'tutorialCompleted': stats.flow.tutorialCompleted,
      'tutorialSkipped': stats.flow.tutorialSkipped,
      'busRideSeen': stats.flow.busVideoSeen,
      'metMia': stats.flow.introDialogueSeen,
      'lastMap': stats.flow.lastMapName,
    },
    'levels': {
      for (final story in storyLevels)
        '${story.number}': {
          'place': story.place,
          'done': stats.isDone(story.number),
          'available': story.available,
          'tasksDone':
              byLevel[story.number]
                  ?.where((r) => r.status == TaskStatus.done)
                  .length ??
              0,
          'totalTasks': byLevel[story.number]?.length ?? 0,
          'score': stats.levelPoints(story.number),
          'wrongAnswers': stats.wrongByLevel[story.number] ?? 0,
        },
    },
    'tasks': [
      for (final r in stats.rows)
        {
          'level': r.level,
          'task': r.task,
          'place': r.place,
          'status': r.status.name,
          'done': r.status == TaskStatus.done,
          'attempts': r.attempts,
          'wrongAnswers': r.wrongAnswers,
        },
    ],
  };
}

/// Reads a student from their `users/{uid}` document (what the phone
/// uploads with [progressDocument]).
StudentSummary studentFromUserDoc(String uid, Map<String, dynamic> data) {
  final player = data['player'] is Map
      ? Map<String, dynamic>.from(data['player'] as Map)
      : const <String, dynamic>{};
  final progress = data['progress'] is Map
      ? Map<String, dynamic>.from(data['progress'] as Map)
      : const <String, dynamic>{};
  final updated = progress['updatedAt'];
  return StudentSummary(
    userId: uid,
    characterName:
        (player['name'] as String?) ?? (data['playerName'] as String?) ?? '',
    fullName: (player['fullName'] as String?) ?? '',
    section: (player['section'] as String?) ?? '',
    email: (data['email'] as String?) ?? '',
    reportedLevel: (progress['level'] as num?)?.toInt(),
    updatedAt: updated is Timestamp ? updated.toDate() : null,
    tasks: [
      for (final t in (progress['tasks'] as List?) ?? const [])
        if (t is Map) TaskResult.fromMap(Map<String, dynamic>.from(t)),
    ],
    levelsDone: levelNumbers(progress['levelsDone']),
    journey: progress['journey'] is Map
        ? PlayerJourney.fromMap(
            Map<String, dynamic>.from(progress['journey'] as Map),
          )
        : PlayerJourney.initial,
    story: progress['story'] is Map
        ? StudentStory.fromMap(
            Map<String, dynamic>.from(progress['story'] as Map),
          )
        : const StudentStory(),
  );
}

/// The phone's link to Firebase for progress and ranks.
abstract interface class ProgressCloud {
  Future<AccountStatus> status(String uid);

  /// Saves the player's profile, email and readable progress.
  Future<void> uploadProgress(
    String uid, {
    required PlayerConfig player,
    required PlayerStats stats,
    String? email,
  });

  Future<void> uploadLeaderboardEntry(LeaderboardEntry entry);

  /// Every player's rank entry.
  Future<List<LeaderboardEntry>> leaderboard();
}

class FirestoreProgressCloud implements ProgressCloud {
  FirestoreProgressCloud({FirebaseFirestore? firestore})
    : _dbOverride = firestore;

  final FirebaseFirestore? _dbOverride;
  FirebaseFirestore get _db => _dbOverride ?? FirebaseFirestore.instance;

  @override
  Future<AccountStatus> status(String uid) async {
    final results = await Future.wait([
      _db.collection('removedAccounts').doc(uid).get(),
      _db.collection('admins').doc(uid).get(),
    ]);
    if (results[0].exists) return AccountStatus.removed;
    if (results[1].exists) return AccountStatus.admin;
    return AccountStatus.player;
  }

  @override
  Future<void> uploadProgress(
    String uid, {
    required PlayerConfig player,
    required PlayerStats stats,
    String? email,
  }) => _db.collection('users').doc(uid).set({
    'player': player.toJson(),
    'playerName': player.name,
    'email': ?email,
    'progress': {
      ...progressDocument(stats),
      'updatedAt': FieldValue.serverTimestamp(),
    },
  }, SetOptions(merge: true));

  @override
  Future<void> uploadLeaderboardEntry(LeaderboardEntry entry) => _db
      .collection('leaderboard')
      .doc(entry.userId)
      .set({...entry.toMap(), 'updatedAt': FieldValue.serverTimestamp()});

  @override
  Future<List<LeaderboardEntry>> leaderboard() async {
    final snap = await _db
        .collection('leaderboard')
        .orderBy('points', descending: true)
        .limit(200)
        .get();
    return LeaderboardEntry.ranked([
      for (final doc in snap.docs) LeaderboardEntry.fromMap(doc.id, doc.data()),
    ]);
  }
}
