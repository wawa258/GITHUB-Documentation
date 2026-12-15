import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/record_fields.dart';
import '../models/student_models.dart';
import 'progress_cloud_service.dart';

/// A problem report sent from the game.
class ProblemReport {
  const ProblemReport({
    required this.id,
    required this.userId,
    required this.category,
    required this.message,
    this.email = '',
    this.platform = '',
    this.status = 'new',
    this.createdAt,
  });

  final String id;
  final String userId;
  final String email;
  final String category;
  final String message;
  final String platform;

  /// 'new' or 'done'.
  final String status;
  final DateTime? createdAt;

  bool get isDone => status == 'done';

  factory ProblemReport.fromMap(String id, Map<String, dynamic> data) =>
      ProblemReport(
        id: id,
        userId: textField(data['userId']),
        email: textField(data['email']),
        category: textField(data['category'], or: 'Other'),
        message: textField(data['message']),
        platform: textField(data['platform']),
        status: textField(data['status'], or: 'new'),
        createdAt: _time(data['createdAt']),
      );
}

/// One entry of a player's activity history.
class ActivityEntry {
  const ActivityEntry({
    required this.userId,
    required this.type,
    required this.title,
    this.detail = '',
    this.platform = '',
    this.createdAt,
  });

  final String userId;
  final String type;
  final String title;
  final String detail;
  final String platform;
  final DateTime? createdAt;

  factory ActivityEntry.fromMap(String userId, Map<String, dynamic> data) =>
      ActivityEntry(
        userId: userId,
        type: textField(data['type']),
        title: textField(data['title']),
        detail: textField(data['detail']),
        platform: textField(data['platform']),
        createdAt: _time(data['createdAt']),
      );
}

DateTime? _time(Object? value) => value is Timestamp ? value.toDate() : null;

/// Something an administrator did on the website.
class AdminLogEntry {
  const AdminLogEntry({
    required this.admin,
    required this.action,
    this.detail = '',
    this.at,
  });

  /// The administrator's email.
  final String admin;

  /// One of [AdminAction].
  final String action;

  /// What it was done to, e.g. the student's name.
  final String detail;
  final DateTime? at;

  factory AdminLogEntry.fromMap(Map<String, dynamic> data) => AdminLogEntry(
    admin: textField(data['adminEmail'], or: textField(data['adminUid'])),
    action: textField(data['action']),
    detail: textField(data['detail']),
    at: _time(data['at']),
  );
}

/// The administrator actions kept in `adminLog/`.
abstract final class AdminAction {
  static const editStudent = 'edit_student';
  static const removeStudent = 'remove_student';
  static const downloadBackup = 'download_backup';
  static const restoreBackup = 'restore_backup';

  static String label(String action) => switch (action) {
    editStudent => 'Edited a student',
    removeStudent => 'Removed a student',
    downloadBackup => 'Downloaded a backup',
    restoreBackup => 'Restored a backup',
    _ => action,
  };
}

/// What a backup file holds, counted.
class BackupCounts {
  const BackupCounts({
    required this.students,
    required this.activity,
    required this.reports,
  });

  final int students;
  final int activity;
  final int reports;

  @override
  String toString() =>
      '$students students, $activity activity entries, $reports reports';
}

/// What the administrator manages on the website.
///
/// The administrator is an account with a document at `admins/{uid}`.
abstract interface class AdminRepository {
  /// Every player with their whole progress.
  Future<List<StudentSummary>> students();

  /// The activity history of one player, newest first.
  Future<List<ActivityEntry>> activityOf(String uid);

  /// The newest activity of all players.
  Future<List<ActivityEntry>> recentActivity({int limit = 200});

  /// Changes a player's character name, full name and section.
  Future<void> updateStudent(
    String uid, {
    required String characterName,
    required String fullName,
    required String section,
  });

  /// Deletes the player's data and blocks the account from signing in.
  /// The rules only allow it within minutes of typing the password. [name]
  /// is kept in the log, as the profile is gone afterwards.
  Future<void> removeStudent(String uid, {String name = ''});

  /// What administrators did, newest first.
  Future<List<AdminLogEntry>> adminLog();

  /// Problem reports from players, newest first.
  Future<List<ProblemReport>> reports();

  /// Marks a report as handled ('done') or open again ('new').
  Future<void> setReportStatus(String reportId, String status);

  /// Everything needed to restore the players' data, as JSON-safe values.
  Future<Map<String, Object?>> exportBackup();

  /// Writes a backup made by [exportBackup] back into the database.
  Future<BackupCounts> restoreBackup(Map<String, Object?> backup);

  /// When the administrator last downloaded a backup, or null if never.
  Future<DateTime?> lastBackupAt();

  /// Notes that a backup was downloaded now, so the website can remind the
  /// administrator when the next one is due.
  Future<void> recordBackup(BackupCounts counts);
}

/// Days between backups before the website reminds the administrator.
const backupIntervalDays = 7;

/// Whether a new backup is due.
bool backupOverdue(DateTime? last, DateTime now) =>
    last == null || now.difference(last).inDays >= backupIntervalDays;

/// "today", "yesterday" or "N days ago".
String backupAge(DateTime last, DateTime now) {
  final days = DateTime(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime(last.year, last.month, last.day)).inDays;
  if (days <= 0) return 'today';
  if (days == 1) return 'yesterday';
  return '$days days ago';
}

/// Format version of backup files.
const backupFormat = 'codenect-backup-1';

/// Turns Firestore values into JSON (timestamps become `{"__time": iso}`).
Object? toBackupValue(Object? value) => switch (value) {
  Timestamp t => {'__time': t.toDate().toUtc().toIso8601String()},
  DateTime d => {'__time': d.toUtc().toIso8601String()},
  GeoPoint g => {
    '__geo': [g.latitude, g.longitude],
  },
  Map m => {for (final e in m.entries) '${e.key}': toBackupValue(e.value)},
  List l => [for (final v in l) toBackupValue(v)],
  num n when !n.isFinite => null,
  null || num() || bool() || String() => value,
  // The game writes nothing else. JSON cannot hold it, and one such value
  // must not stop the backup of everyone's data.
  _ => '$value',
};

/// The reverse of [toBackupValue].
Object? fromBackupValue(Object? value) {
  if (value is Map) {
    if (value.length == 1 && value['__time'] is String) {
      final time = DateTime.tryParse(value['__time'] as String);
      if (time != null) return Timestamp.fromDate(time);
    }
    if (value.length == 1) {
      if (value['__geo'] case [num lat, num lng]
          when lat.abs() <= 90 && lng.abs() <= 180) {
        return GeoPoint(lat.toDouble(), lng.toDouble());
      }
    }
    return {
      for (final e in value.entries) '${e.key}': fromBackupValue(e.value),
    };
  }
  if (value is List) return [for (final v in value) fromBackupValue(v)];
  return value;
}

/// Counts what a backup file holds, or throws [FormatException].
BackupCounts countBackup(Map<String, Object?> backup) {
  if (backup['format'] != backupFormat) {
    throw const FormatException('This is not a Codenect backup file.');
  }
  final users = (backup['users'] as Map?) ?? const {};
  var activity = 0;
  for (final u in users.values) {
    activity += ((u as Map)['activity'] as Map?)?.length ?? 0;
  }
  return BackupCounts(
    students: users.length,
    activity: activity,
    reports: ((backup['reports'] as Map?) ?? const {}).length,
  );
}

class FirestoreAdminRepository implements AdminRepository {
  FirestoreAdminRepository({
    FirebaseFirestore? firestore,
    required this.currentAdmin,
  }) : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  /// The signed-in administrator, written in the log.
  final ({String uid, String email}) Function() currentAdmin;

  /// Adds a log entry to [batch], so an action and its entry are saved
  /// together or not at all.
  void _log(
    WriteBatch batch,
    String action, {
    String targetUid = '',
    String detail = '',
  }) {
    final admin = currentAdmin();
    batch.set(_db.collection('adminLog').doc(), {
      'adminUid': admin.uid,
      'adminEmail': admin.email,
      'action': action,
      'targetUid': targetUid,
      'detail': detail,
      'at': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<List<AdminLogEntry>> adminLog() async {
    final snap = await _db
        .collection('adminLog')
        .orderBy('at', descending: true)
        .limit(200)
        .get();
    return [for (final doc in snap.docs) AdminLogEntry.fromMap(doc.data())];
  }

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');

  @override
  Future<List<StudentSummary>> students() async {
    final snap = await _users.get();
    return [
      for (final doc in snap.docs)
        if (doc.data()['player'] is Map) studentFromUserDoc(doc.id, doc.data()),
    ]..sort((a, b) {
      final byLevel = b.level.compareTo(a.level);
      if (byLevel != 0) return byLevel;
      return b.totalScore.compareTo(a.totalScore);
    });
  }

  @override
  Future<List<ActivityEntry>> activityOf(String uid) async {
    final snap = await _users
        .doc(uid)
        .collection('activity')
        .orderBy('createdAt', descending: true)
        .limit(300)
        .get();
    return [
      for (final doc in snap.docs) ActivityEntry.fromMap(uid, doc.data()),
    ];
  }

  @override
  Future<List<ActivityEntry>> recentActivity({int limit = 200}) async {
    final snap = await _db
        .collectionGroup('activity')
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .get();
    return [
      for (final doc in snap.docs)
        ActivityEntry.fromMap(
          doc.reference.parent.parent?.id ?? '',
          doc.data(),
        ),
    ];
  }

  @override
  Future<void> updateStudent(
    String uid, {
    required String characterName,
    required String fullName,
    required String section,
  }) async {
    final batch = _db.batch()
      ..update(_users.doc(uid), {
        'player.name': characterName,
        'player.fullName': fullName,
        'player.section': section,
        'playerName': characterName,
        'editedByAdminAt': FieldValue.serverTimestamp(),
      });
    final rank = await _db.collection('leaderboard').doc(uid).get();
    if (rank.exists) {
      batch.update(rank.reference, {
        'characterName': characterName,
        'section': section,
      });
    }
    _log(
      batch,
      AdminAction.editStudent,
      targetUid: uid,
      detail: '$characterName ($fullName)',
    );
    await batch.commit();
  }

  @override
  Future<void> removeStudent(String uid, {String name = ''}) async {
    final user = _users.doc(uid);
    final docs = <DocumentReference>[
      ...(await user.collection('activity').get()).docs.map((d) => d.reference),
      ...(await user.collection('gameSave').get()).docs.map((d) => d.reference),
      ...(await user.collection('gameProgress').get()).docs.map(
        (d) => d.reference,
      ),
      _db.collection('leaderboard').doc(uid),
      user,
    ];
    // Block first, so the phone cannot upload the data again.
    final block = _db.batch()
      ..set(_db.collection('removedAccounts').doc(uid), {
        'removedAt': FieldValue.serverTimestamp(),
      });
    _log(block, AdminAction.removeStudent, targetUid: uid, detail: name);
    await block.commit();
    for (var i = 0; i < docs.length; i += 400) {
      final batch = _db.batch();
      for (final d in docs.skip(i).take(400)) {
        batch.delete(d);
      }
      await batch.commit();
    }
  }

  @override
  Future<List<ProblemReport>> reports() async {
    final snap = await _db
        .collection('reports')
        .orderBy('createdAt', descending: true)
        .limit(300)
        .get();
    return [
      for (final doc in snap.docs) ProblemReport.fromMap(doc.id, doc.data()),
    ];
  }

  @override
  Future<void> setReportStatus(String reportId, String status) => _db
      .collection('reports')
      .doc(reportId)
      .update({'status': status, 'handledAt': FieldValue.serverTimestamp()});

  Future<Map<String, Object?>> _docs(Query<Map<String, dynamic>> q) async => {
    for (final d in (await q.get()).docs) d.id: toBackupValue(d.data()),
  };

  @override
  Future<Map<String, Object?>> exportBackup() async {
    final users = <String, Object?>{};
    for (final doc in (await _users.get()).docs) {
      final ref = _users.doc(doc.id);
      users[doc.id] = {
        'profile': toBackupValue(doc.data()),
        'gameSave': await _docs(ref.collection('gameSave')),
        'gameProgress': await _docs(ref.collection('gameProgress')),
        'activity': await _docs(ref.collection('activity')),
      };
    }
    return {
      'format': backupFormat,
      'project': 'codenect-mobile',
      'createdAt': DateTime.now().toUtc().toIso8601String(),
      'users': users,
      'leaderboard': await _docs(_db.collection('leaderboard')),
      'reports': await _docs(_db.collection('reports')),
    };
  }

  DocumentReference<Map<String, dynamic>> get _backupLog =>
      _db.collection('adminMeta').doc('backup');

  @override
  Future<DateTime?> lastBackupAt() async =>
      ((await _backupLog.get()).data()?['lastBackupAt'] as Timestamp?)
          ?.toDate();

  @override
  Future<void> recordBackup(BackupCounts counts) {
    final batch = _db.batch()
      ..set(_backupLog, {
        'lastBackupAt': FieldValue.serverTimestamp(),
        'students': counts.students,
        'activity': counts.activity,
        'reports': counts.reports,
      });
    _log(batch, AdminAction.downloadBackup, detail: '$counts');
    return batch.commit();
  }

  @override
  Future<BackupCounts> restoreBackup(Map<String, Object?> backup) async {
    final counts = countBackup(backup);
    final writes = <(DocumentReference<Map<String, dynamic>>, Object?)>[];
    void add(DocumentReference<Map<String, dynamic>> ref, Object? data) =>
        writes.add((ref, data));

    final users = (backup['users'] as Map?) ?? const {};
    for (final MapEntry(key: uid, value: u) in users.entries) {
      final user = _users.doc('$uid');
      final data = u as Map;
      add(user, data['profile']);
      for (final sub in ['gameSave', 'gameProgress', 'activity']) {
        for (final MapEntry(key: id, value: doc)
            in ((data[sub] as Map?) ?? const {}).entries) {
          add(user.collection(sub).doc('$id'), doc);
        }
      }
    }
    for (final MapEntry(key: id, value: doc)
        in ((backup['leaderboard'] as Map?) ?? const {}).entries) {
      add(_db.collection('leaderboard').doc('$id'), doc);
    }
    for (final MapEntry(key: id, value: doc)
        in ((backup['reports'] as Map?) ?? const {}).entries) {
      add(_db.collection('reports').doc('$id'), doc);
    }
    // Logged first, so a restore that stops halfway is on record too.
    final start = _db.batch();
    _log(start, AdminAction.restoreBackup, detail: '$counts');
    await start.commit();
    for (var i = 0; i < writes.length; i += 400) {
      final batch = _db.batch();
      for (final (ref, data) in writes.skip(i).take(400)) {
        final value = fromBackupValue(data);
        if (value is Map<String, Object?>) {
          batch.set(ref, value, SetOptions(merge: true));
        }
      }
      await batch.commit();
    }
    return counts;
  }
}
