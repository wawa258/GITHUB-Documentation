import 'package:cloud_firestore/cloud_firestore.dart';

abstract interface class GameProgressStore {
  Future<GameProgress> load(String userId);
  Future<GameProgress> completeQuest(String userId, int questId);
}

class GameProgress {
  const GameProgress({
    required this.level,
    required this.experience,
    required this.points,
    this.completedQuestIds = const {},
  });

  static const int questCount = 4;
  static const int experiencePerQuest = 25;
  static const int pointsPerQuest = 10;
  static const int experiencePerLevel = 100;

  static const initial = GameProgress(level: 1, experience: 0, points: 0);

  final int level;
  final int experience;
  final int points;
  final Set<int> completedQuestIds;

  bool get isEmpty =>
      experience == 0 && points == 0 && completedQuestIds.isEmpty;

  GameProgress completeQuest(int questId) {
    if (questId < 0 || questId >= questCount) {
      throw RangeError.range(questId, 0, questCount - 1, 'questId');
    }
    if (completedQuestIds.contains(questId)) return this;

    final updatedExperience = experience + experiencePerQuest;
    return GameProgress(
      level: updatedExperience ~/ experiencePerLevel + 1,
      experience: updatedExperience,
      points: points + pointsPerQuest,
      completedQuestIds: {...completedQuestIds, questId},
    );
  }

  GameProgress merge(GameProgress other) {
    final mergedQuestIds = {...completedQuestIds, ...other.completedQuestIds};
    final questExperience = mergedQuestIds.length * experiencePerQuest;
    final questPoints = mergedQuestIds.length * pointsPerQuest;
    final mergedExperience = _maximum(
      _maximum(experience, other.experience),
      questExperience,
    );
    final mergedPoints = _maximum(
      _maximum(points, other.points),
      questPoints,
    );

    if (mergedExperience == experience &&
        mergedPoints == points &&
        mergedQuestIds.length == completedQuestIds.length &&
        mergedQuestIds.containsAll(completedQuestIds)) {
      return this;
    }

    return GameProgress(
      level: mergedExperience ~/ experiencePerLevel + 1,
      experience: mergedExperience,
      points: mergedPoints,
      completedQuestIds: mergedQuestIds,
    );
  }

  static int _maximum(int left, int right) => left > right ? left : right;

  Map<String, Object> toMap() {
    final questIds = completedQuestIds.toList()..sort();
    return {
      'level': level,
      'experience': experience,
      'points': points,
      'completedQuestIds': questIds,
    };
  }

  factory GameProgress.fromMap(Map<String, dynamic> data) {
    final level = data['level'];
    final experience = data['experience'];
    final points = data['points'];
    final rawQuestIds = data['completedQuestIds'];
    if (level is! num ||
        experience is! num ||
        points is! num ||
        rawQuestIds is! List ||
        level.toInt() != level ||
        experience.toInt() != experience ||
        points.toInt() != points) {
      throw const FormatException('Stored game progress has invalid fields.');
    }

    final questIds = <int>{};
    for (final rawQuestId in rawQuestIds) {
      if (rawQuestId is! num || rawQuestId.toInt() != rawQuestId) {
        throw const FormatException('Stored quest IDs must be integers.');
      }
      final questId = rawQuestId.toInt();
      if (questId < 0 || questId >= questCount) {
        throw const FormatException(
          'Stored game progress has an invalid quest ID.',
        );
      }
      questIds.add(questId);
    }

    final parsedLevel = level.toInt();
    final parsedExperience = experience.toInt();
    final parsedPoints = points.toInt();
    if (parsedLevel < 1 ||
        parsedExperience < 0 ||
        parsedPoints < 0 ||
        parsedLevel != parsedExperience ~/ experiencePerLevel + 1) {
      throw const FormatException('Stored game progress values are invalid.');
    }

    return GameProgress(
      level: parsedLevel,
      experience: parsedExperience,
      points: parsedPoints,
      completedQuestIds: questIds,
    );
  }
}

class GameProgressService implements GameProgressStore {
  GameProgressService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  static final GameProgressService instance = GameProgressService();

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _progressDocument(String userId) {
    if (userId.trim().isEmpty) {
      throw ArgumentError.value(userId, 'userId', 'Must not be empty.');
    }
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('gameProgress')
        .doc('current');
  }

  @override
  Future<GameProgress> load(String userId) async {
    final snapshot = await _progressDocument(userId).get();
    final data = snapshot.data();
    if (!snapshot.exists) return GameProgress.initial;
    if (data == null) {
      throw const FormatException('Stored game progress is missing its data.');
    }
    return GameProgress.fromMap(data);
  }

  @override
  Future<GameProgress> completeQuest(String userId, int questId) {
    final document = _progressDocument(userId);
    return _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(document);
      final data = snapshot.data();
      if (snapshot.exists && data == null) {
        throw const FormatException(
          'Stored game progress is missing its data.',
        );
      }

      final current = snapshot.exists
          ? GameProgress.fromMap(data!)
          : GameProgress.initial;
      final updated = current.completeQuest(questId);
      if (identical(current, updated)) return current;

      transaction.set(document, {
        ...updated.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      return updated;
    });
  }

  Future<GameProgress> mergeOfflineProgress(
    String userId,
    GameProgress offlineProgress,
  ) {
    final document = _progressDocument(userId);
    return _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(document);
      final data = snapshot.data();
      if (snapshot.exists && data == null) {
        throw const FormatException(
          'Stored game progress is missing its data.',
        );
      }

      final current = snapshot.exists
          ? GameProgress.fromMap(data!)
          : GameProgress.initial;
      final merged = current.merge(offlineProgress);
      if (identical(current, merged)) return current;

      transaction.set(document, {
        ...merged.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      return merged;
    });
  }
}
