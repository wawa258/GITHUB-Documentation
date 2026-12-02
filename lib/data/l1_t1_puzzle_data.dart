enum PuzzleMode { click, drag }

class PuzzleBlank {
  const PuzzleBlank({
    required this.number,
    required this.line,
    required this.before,
    required this.after,
  });

  final int number;
  final int line;
  final String before;
  final String after;
}

class PuzzleExplanation {
  const PuzzleExplanation({
    required this.number,
    required this.code,
    required this.description,
  });

  final int number;
  final String code;
  final String description;
}

class PuzzleData {
  const PuzzleData({
    required this.id,
    required this.title,
    required this.fileName,
    required this.instruction,
    required this.fixedLines,
    required this.mode,
    required this.removeFromPool,
    required this.chips,
    required this.blanks,
    required this.answers,
    required this.explanations,
    required this.hint,
    required this.reward,
    required this.wrongAnswerPenalty,
    required this.hintPenalty,
    required this.levelTaskCount,
    required this.completedMessage,
  });

  final String id;
  final String title;
  final String fileName;
  final String instruction;
  final Map<int, String> fixedLines;
  final PuzzleMode mode;
  final bool removeFromPool;
  final List<String> chips;
  final List<PuzzleBlank> blanks;
  final List<String> answers;
  final List<PuzzleExplanation> explanations;
  final String hint;
  final int reward;
  final int wrongAnswerPenalty;
  final int hintPenalty;
  final int levelTaskCount;
  final String completedMessage;

  bool isCorrect(List<String?> values) =>
      values.length == answers.length &&
      List<bool>.generate(
        answers.length,
        (index) => values[index] == answers[index],
      ).every((correct) => correct);
}

const l1T1Puzzle = PuzzleData(
  id: 'L1-T1',
  title: 'LEVEL 1 TASK',
  fileName: 'task_functions.h',
  instruction:
      'Try to put the code into the right place of this file. '
      'Fill all three numbered blanks.',
  fixedLines: {2: 'void addTask();'},
  mode: PuzzleMode.drag,
  removeFromPool: false,
  chips: [
    '#define',
    '#include',
    'viewTasks',
    'viewTask',
    'void',
    'int',
    'MAX_TASKS',
    '100',
  ],
  blanks: [
    PuzzleBlank(number: 1, line: 1, before: '', after: ' MAX_TASKS 100'),
    PuzzleBlank(number: 2, line: 3, before: 'void ', after: '();'),
    PuzzleBlank(number: 3, line: 4, before: '', after: ' completeTask();'),
  ],
  answers: ['#define', 'viewTasks', 'void'],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code: '#define MAX_TASKS 100',
      description: '#define creates the capacity constant MAX_TASKS.',
    ),
    PuzzleExplanation(
      number: 2,
      code: 'void viewTasks();',
      description: 'The name must match viewTasks exactly, including the s.',
    ),
    PuzzleExplanation(
      number: 3,
      code: 'void completeTask();',
      description: 'void means this function returns no value.',
    ),
  ],
  hint:
      '#define names a constant, the function name must match the one used '
      'later, and these functions return nothing.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 5,
  completedMessage:
      "Mia's program has its menu board. Next, give her tasks a place to stay.",
);
