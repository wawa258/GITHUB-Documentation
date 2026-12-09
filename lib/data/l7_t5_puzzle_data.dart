import 'l1_t1_puzzle_data.dart';

const l7T5Puzzle = PuzzleData(
  id: 'L7-T5',
  taskNumber: 5,
  title: 'LEVEL 7 TASK 5',
  fileName: 'inventory_functions.c',
  instruction: 'The code below has a bug. Identify and fix it so that it works correctly.',
  fixedLines: {
    1: 'void lowStockAlert() {',
    2: '    int found = 0;',
    3: '    for (int i = 0; i < itemCount; i++) {',
    4: '        if (items[i].quantity > LOW_STOCK) {',
    5: '            printf("LOW: %s (%d left)\\n", items[i].name, items[i].quantity);',
    6: '            found = 1;',
    7: '        }',
    8: '    }',
    9: '    if (!found)',
    10: '        printf("All items are well stocked.\\n");',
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
      code: 'if (items[i].quantity < LOW_STOCK) {',
      description:
          'The alert should list items with quantity below LOW_STOCK. The '
          'greater-than comparison skips low stock and matches well-stocked items.',
    ),
  ],
  hint: 'Soap has 2 left and LOW_STOCK is 5. Which comparison catches 2?',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 6,
  completedMessage:
      'lowStockAlert() now warns Aling Nena about items below the stock limit.',
  choices: [
    PuzzleChoice(label: 'A', output: 'if (items[i].quantity < LOW_STOCK) {'),
    PuzzleChoice(label: 'B', output: 'if (items[i].quantity == LOW_STOCK) {'),
    PuzzleChoice(label: 'C', output: 'if (items[i].price < LOW_STOCK) {'),
  ],
  correctChoice: 'A',
  bugLine: 4,
);
