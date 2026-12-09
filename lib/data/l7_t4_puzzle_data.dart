import 'l1_t1_puzzle_data.dart';

const l7T4Puzzle = PuzzleData(
  id: 'L7-T4',
  taskNumber: 4,
  title: 'LEVEL 7 TASK 4',
  fileName: 'inventory_functions.c',
  instruction: 'Try to put the code into the right place of this file.',
  fixedLines: {
    1: 'void updateStock() {',
    2: '    int id, change;',
    3: '    printf("Item number: ");',
    4: '    scanf("%d", &id);',
    5: '    printf("Change (+ add, - sell): ");',
    6: '    scanf("%d", &change);',
    7: '    getchar();',
    8: '',
    9: '    if (items[id - 1].quantity + change ',
    10: '        printf("Not enough stock.\\n");',
    11: '        return;',
    12: '    }',
    13: '    items[id - 1].quantity += change;',
    14: '    printf("New quantity: %d\\n", items[id - 1].quantity);',
    15: '}',
  },
  mode: PuzzleMode.drag,
  removeFromPool: false,
  chips: ['<', '>', '+=', '-=', 'quantity', 'price'],
  blanks: [
    PuzzleBlank(
      number: 1,
      line: 9,
      before: '    if (items[id - 1].quantity + change ',
      after: ' 0) {',
    ),
    PuzzleBlank(
      number: 2,
      line: 13,
      before: '    items[id - 1].quantity ',
      after: ' change;',
    ),
    PuzzleBlank(
      number: 3,
      line: 14,
      before: '    printf("New quantity: %d\\n", items[id - 1].',
      after: ');',
    ),
  ],
  answers: ['<', '+=', 'quantity'],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code: 'if (items[id - 1].quantity + change < 0)',
      description:
          'Refuse an update if it would make the item quantity negative.',
    ),
    PuzzleExplanation(
      number: 2,
      code: 'items[id - 1].quantity += change;',
      description:
          'Adding change works for deliveries and sales: a negative change '
          'subtracts stock.',
    ),
    PuzzleExplanation(
      number: 3,
      code: 'items[id - 1].quantity',
      description: 'Print the updated quantity after applying the change.',
    ),
  ],
  hint:
      'Block an update when the result is below zero. Otherwise add change '
      'to quantity and print the new quantity.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 6,
  completedMessage: 'updateStock() now handles sales and deliveries without allowing negative stock.',
);
