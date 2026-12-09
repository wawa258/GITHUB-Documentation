import 'l1_t1_puzzle_data.dart';

const l7T1Puzzle = PuzzleData(
  id: 'L7-T1',
  taskNumber: 1,
  title: 'LEVEL 7 TASK 1',
  fileName: 'inventory_functions.h',
  instruction: 'Try to put the code into the right place of this file.',
  fixedLines: {
    1: '#define MAX_ITEMS 100',
    2: '// warn when stock drops below 5',
    4: 'struct Item {',
    5: '    char name[50];',
    7: '    float price;',
    8: '};',
    9: '',
    10: 'void addItem();',
    11: 'void viewItems();',
    12: 'void updateStock();',
  },
  mode: PuzzleMode.drag,
  removeFromPool: false,
  chips: ['5', '10', 'quantity', 'amount', 'lowStockAlert', 'LowStockAlert'],
  blanks: [
    PuzzleBlank(number: 1, line: 3, before: '#define LOW_STOCK ', after: ''),
    PuzzleBlank(number: 2, line: 6, before: '    int ', after: ';'),
    PuzzleBlank(number: 3, line: 13, before: 'void ', after: '();'),
  ],
  answers: ['5', 'quantity', 'lowStockAlert'],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code: '#define LOW_STOCK 5',
      description: 'Stock below 5 is treated as low.',
    ),
    PuzzleExplanation(
      number: 2,
      code: 'int quantity;',
      description: 'Each item stores a whole-number quantity.',
    ),
    PuzzleExplanation(
      number: 3,
      code: 'void lowStockAlert();',
      description:
          'lowStockAlert is the final function declared in the header.',
    ),
  ],
  hint:
      'Set the LOW_STOCK threshold to 5, store inventory count in quantity, '
      'and declare lowStockAlert.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 6,
  completedMessage: 'The inventory header now defines the low-stock threshold and item fields.',
);
