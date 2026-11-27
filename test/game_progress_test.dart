import 'package:codenect_project/services/game_progress_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('quest rewards are one-time and every 100 XP advances a level', () {
    var progress = GameProgress.initial;
    for (var questId = 0; questId < GameProgress.questCount; questId++) {
      progress = progress.completeQuest(questId);
    }

    expect(progress.experience, 100);
    expect(progress.points, 40);
    expect(progress.level, 2);
    expect(progress.completedQuestIds, {0, 1, 2, 3});
    expect(progress.completeQuest(0), same(progress));
  });

  test('progress round-trips through its Firestore map', () {
    final progress = GameProgress.initial
        .completeQuest(2)
        .completeQuest(0);

    final restored = GameProgress.fromMap(progress.toMap());

    expect(restored.level, progress.level);
    expect(restored.experience, progress.experience);
    expect(restored.points, progress.points);
    expect(restored.completedQuestIds, progress.completedQuestIds);
  });

  test('merges offline and account quest progress without double rewards', () {
    final offline = GameProgress.initial
        .completeQuest(0)
        .completeQuest(1);
    final account = GameProgress.initial
        .completeQuest(2)
        .completeQuest(3);

    final merged = account.merge(offline);

    expect(merged.level, 2);
    expect(merged.experience, 100);
    expect(merged.points, 40);
    expect(merged.completedQuestIds, {0, 1, 2, 3});
    expect(merged.merge(offline).experience, 100);
  });

  test('rejects inconsistent stored level and experience', () {
    expect(
      () => GameProgress.fromMap({
        'level': 2,
        'experience': 25,
        'points': 10,
        'completedQuestIds': [0],
      }),
      throwsFormatException,
    );
  });
}
