// Copy to test/answer_checker_test.dart in your Flutter project.
// Runs with `flutter test`. Loads tasks.json directly from disk.
import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:codenect/models/task.dart';
import 'package:codenect/services/answer_checker.dart';
import 'package:codenect/services/scoring.dart';

void main() {
  final raw = jsonDecode(File('assets/data/tasks.json').readAsStringSync());
  final tasks = (raw['tasks'] as List).map((e) => Task.fromJson(e)).toList();

  test('50 tasks, 500 first-try points', () {
    expect(tasks.length, 50);
    expect(tasks.fold<int>(0, (s, t) => s + t.points), 500);
  });

  test('every task accepts its own answer', () {
    for (final t in tasks) {
      switch (t.type) {
        case PuzzleType.drag:
          expect(AnswerChecker.checkDrag(t, t.acceptedAnswers.first), isTrue, reason: t.id);
        case PuzzleType.predict:
          expect(AnswerChecker.checkPredict(t, t.correctOptionId!), isTrue, reason: t.id);
        case PuzzleType.findBug:
          expect(AnswerChecker.checkBugLine(t, t.bugLine), isTrue, reason: t.id);
          expect(AnswerChecker.checkFix(t, t.correctFixId!), isTrue, reason: t.id);
      }
    }
  });

  test('order-independent condition accepted (L3-T5)', () {
    final t = tasks.firstWhere((t) => t.id == 'L3-T5');
    expect(AnswerChecker.checkDrag(t, ['age <= 60', '&&', 'age >= 18']), isTrue);
    expect(AnswerChecker.checkDrag(t, ['age >= 18', '||', 'age <= 60']), isFalse);
  });

  test('attempt points', () {
    const s = Scoring(ScoringRules([10, 8, 6, 4, 2], 3, 5));
    expect([for (var i = 1; i <= 7; i++) s.pointsForAttempt(i)], [10, 8, 6, 4, 2, 2, 2]);
    expect(s.afterWrong(2), WrongAction.explainAndRetry);
    expect(s.afterWrong(3), WrongAction.showHelperBot);
    expect(s.afterWrong(5), WrongAction.revealAnswer);
  });
}
