import 'l1_t1_puzzle_data.dart';

const l6T3Puzzle = PuzzleData(
  id: 'L6-T3',
  taskNumber: 3,
  title: 'LEVEL 6 TASK 3',
  fileName: 'water_functions.c',
  instruction: 'The code below has a bug. Identify and fix it so that it works correctly.',
  fixedLines: {
    1: 'void computeBill() {',
    2: '    for (int i = 0; i < customerCount; i++) {',
    3: '        float u = customers[i].usage;',
    4: '        if (u > 10)',
    5: '            customers[i].bill = u * RATE_MID;',
    6: '        else if (u > 20)',
    7: '            customers[i].bill = u * RATE_HIGH;',
    8: '        else',
    9: '            customers[i].bill = u * RATE_LOW;',
    10: '    }',
    11: '}',
  },
  mode: PuzzleMode.findBug,
  removeFromPool: false,
  chips: [],
  blanks: [],
  answers: [],
  explanations: [
    PuzzleExplanation(
      number: 4,
      code: 'if (u > 10 && u <= 20)',
      description:
          'The medium check must cover only usage greater than 10 and at '
          'most 20. Otherwise usage 25 matches it before the high tier.',
    ),
  ],
  hint:
      'Usage 25 must reach the high tier. Make the medium check cover only '
      '11 through 20 units.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 5,
  completedMessage:
      'computeBill() now separates low, medium and high usage tiers correctly.',
  choices: [
    PuzzleChoice(label: 'A', output: 'if (u > 10 && u <= 20)'),
    PuzzleChoice(label: 'B', output: 'if (u > 10 || u <= 20)'),
    PuzzleChoice(label: 'C', output: 'if (u >= 10)'),
  ],
  correctChoice: 'A',
  bugLine: 4,
);
