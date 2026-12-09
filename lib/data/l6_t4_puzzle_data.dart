import 'l1_t1_puzzle_data.dart';

const l6T4Puzzle = PuzzleData(
  id: 'L6-T4',
  taskNumber: 4,
  title: 'LEVEL 6 TASK 4',
  fileName: 'water_functions.c',
  instruction: 'Read the code and predict what it prints.',
  fixedLines: {
    1: '// Pedro: usage 18, bill 300.0',
    2: '// Rosa:  usage 8,  bill 120.0',
    3: '// customerCount = 2',
    4: '',
    5: 'void viewBills() {',
    6: '    for (int i = 0; i < customerCount; i++) {',
    7: '        printf("%s: %.2f\\n", customers[i].name, customers[i].bill);',
    8: '    }',
    9: '}',
  },
  mode: PuzzleMode.predictOutput,
  removeFromPool: false,
  chips: [],
  blanks: [],
  answers: [],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code: 'Pedro: 300.00\nRosa: 120.00',
      description:
          'The loop prints each customer name and bill. %.2f formats both '
          'bill values with exactly two decimal places.',
    ),
  ],
  hint: 'Follow the loop once per customer. %.2f adds exactly two decimal places.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 5,
  completedMessage:
      'viewBills() prints every customer and its bill with two decimal places.',
  choices: [
    PuzzleChoice(label: 'A', output: 'Pedro: 300.00\nRosa: 120.00'),
    PuzzleChoice(label: 'B', output: 'Pedro: 360.00\nRosa: 120.00'),
    PuzzleChoice(label: 'C', output: 'Pedro: 360.0\nRosa: 120.0'),
    PuzzleChoice(label: 'D', output: 'Pedro: 18.00\nRosa: 8.00'),
  ],
  correctChoice: 'A',
);
