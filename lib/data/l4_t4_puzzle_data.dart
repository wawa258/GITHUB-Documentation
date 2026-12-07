import 'l1_t1_puzzle_data.dart';

const l4T4Puzzle = PuzzleData(
  id: 'L4-T4',
  taskNumber: 4,
  title: 'LEVEL 4 TASK 4',
  fileName: 'grade_functions.c',
  instruction: 'The code below has a bug. Identify and fix it so that it works correctly.',
  fixedLines: {
    1: 'void showSummary() {',
    2: '    float total = 0;',
    3: '    float highest = students[0].average;',
    4: '    float lowest = students[0].average;',
    5: '    for (int i = 0; i < studentCount; i++) {',
    6: '        total += students[i].average;',
    7: '        if (students[i].average < highest)',
    8: '            highest = students[i].average;',
    9: '        if (students[i].average < lowest)',
    10: '            lowest = students[i].average;',
    11: '    }',
    12: '    printf("Class average: %.2f\\n", total / studentCount);',
    13: '    printf("Highest: %.2f\\n", highest);',
    14: '    printf("Lowest: %.2f\\n", lowest);',
    15: '}',
  },
  mode: PuzzleMode.findBug,
  removeFromPool: false,
  chips: [],
  blanks: [],
  answers: [],
  explanations: [
    PuzzleExplanation(
      number: 7,
      code: 'if (students[i].average > highest)',
      description:
          'The highest average should be replaced only when the current '
          'student’s average is greater than it.',
    ),
  ],
  hint:
      'The highest grade should change when we find a bigger one. Check the '
      'direction of the comparison on line 7.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 5,
  completedMessage: 'showSummary() now updates the highest average when it finds a larger one.',
  choices: [
    PuzzleChoice(label: 'A', output: 'if (students[i].average > highest)'),
    PuzzleChoice(label: 'B', output: 'if (students[i].average == highest)'),
    PuzzleChoice(label: 'C', output: 'if (students[i].average <= lowest)'),
  ],
  correctChoice: 'A',
  bugLine: 7,
);
