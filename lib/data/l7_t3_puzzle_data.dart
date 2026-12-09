import 'l1_t1_puzzle_data.dart';

const l7T3Puzzle = PuzzleData(
  id: 'L7-T3',
  taskNumber: 3,
  title: 'LEVEL 7 TASK 3',
  fileName: 'inventory_functions.c',
  instruction: 'Read the code and predict what it prints.',
  fixedLines: {
    1: '// Soap: quantity 10, price 5.00',
    2: '// Rice: quantity 4, price 2.50',
    3: '// itemCount = 2',
    4: '',
    5: 'void viewItems() {',
    6: '    for (int i = 0; i < itemCount; i++) {',
    7: '        printf("%s: %d x %.2f = %.2f\\n",',
    8: '               items[i].name, items[i].quantity, items[i].price,',
    9: '               items[i].quantity * items[i].price);',
    10: '    }',
    11: '}',
  },
  mode: PuzzleMode.predictOutput,
  removeFromPool: false,
  chips: [],
  blanks: [],
  answers: [],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code: 'Soap: 10 x 5.00 = 50.00\nRice: 4 x 2.50 = 10.00',
      description:
          'The total value is quantity multiplied by price: 10 × 5.00 = '
          '50.00 and 4 × 2.50 = 10.00. The %.2f format shows two decimals.',
    ),
  ],
  hint:
      'Multiply each quantity by its price, then format the total with two '
      'decimal places.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 6,
  completedMessage:
      'viewItems() now shows each item, its quantity, price, and total value.',
  choices: [
    PuzzleChoice(
      label: 'A',
      output: 'Soap: 10 x 5.00 = 50.00\nRice: 4 x 2.50 = 10.00',
    ),
    PuzzleChoice(
      label: 'B',
      output: 'Soap: 10 x 5.00 = 15.00\nRice: 4 x 2.50 = 6.50',
    ),
    PuzzleChoice(
      label: 'C',
      output: 'Soap: 10 x 5.00 = 5.00\nRice: 4 x 2.50 = 2.50',
    ),
    PuzzleChoice(label: 'D', output: 'Soap: 10 x 5 = 50\nRice: 4 x 2.5 = 10'),
  ],
  correctChoice: 'A',
);
