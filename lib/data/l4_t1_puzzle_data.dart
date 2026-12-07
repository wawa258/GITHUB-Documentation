import 'l1_t1_puzzle_data.dart';

const l4T1Puzzle = PuzzleData(
  id: 'L4-T1',
  taskNumber: 1,
  title: 'LEVEL 4 TASK 1',
  fileName: 'grade_functions.h',
  instruction: 'Try to put the code into the right place of this file.',
  fixedLines: {
    1: '#define MAX_STUDENTS 30',
    2: '',
    3: 'struct Student {',
    4: '    char name[50];',
    6: '    float average;',
    7: '};',
    8: '',
    10: 'void addGrades();',
    11: 'void viewGrades();',
    13: '',
  },
  mode: PuzzleMode.drag,
  removeFromPool: false,
  chips: [
    'grades',
    'grade',
    'float',
    'int',
    'void',
    'showSummary',
    'showSummaries',
  ],
  blanks: [
    PuzzleBlank(number: 1, line: 5, before: '    float ', after: '[3];'),
    PuzzleBlank(
      number: 2,
      line: 9,
      before: '',
      after: ' computeAverage(float a, float b, float c);',
    ),
    PuzzleBlank(number: 3, line: 12, before: 'void ', after: '();'),
  ],
  answers: ['grades', 'float', 'showSummary'],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code: 'float grades[3];',
      description:
          'Each student has three grades, stored together in an array.',
    ),
    PuzzleExplanation(
      number: 2,
      code: 'float computeAverage(float a, float b, float c);',
      description:
          'The average can include decimals, so computeAverage returns float.',
    ),
    PuzzleExplanation(
      number: 3,
      code: 'void showSummary();',
      description: 'The final declared job is showSummary.',
    ),
  ],
  hint:
      'Use grades for the three-value array, float for the average result, '
      'and showSummary for the final function.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 5,
  completedMessage:
      'The grade header now keeps each student’s grades and average together.',
);
