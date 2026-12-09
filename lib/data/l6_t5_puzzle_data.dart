import 'l1_t1_puzzle_data.dart';

const l6T5Puzzle = PuzzleData(
  id: 'L6-T5',
  taskNumber: 5,
  title: 'LEVEL 6 TASK 5',
  fileName: 'main.c',
  instruction: 'Try to put the code into the right place of this file.',
  fixedLines: {
    1: '#include <stdio.h>',
    2: '#include "water_functions.h"',
    3: '',
    4: 'int main() {',
    5: '    int choice;',
    6: '',
    7: '    do {',
    8: '        printf("\\n1. Add Customer\\n2. Compute Bill\\n3. View Bills\\n4. Exit\\n");',
    9: '        printf("Choice: ");',
    10: '        scanf("%d", &choice);',
    11: '        getchar();',
    12: '',
    13: '        switch (choice) {',
    14: '            case 1: addCustomer(); break;',
    16: '            case 3: viewBills(); break;',
    19: '        }',
    22: '    return 0;',
    23: '}',
  },
  mode: PuzzleMode.drag,
  removeFromPool: false,
  chips: [
    'computeBill',
    '4',
    'viewBills',
    'Invalid choice!',
    'Goodbye',
    '!=',
    '==',
  ],
  blanks: [
    PuzzleBlank(
      number: 1,
      line: 15,
      before: '            case 2: ',
      after: '(); break;',
    ),
    PuzzleBlank(
      number: 2,
      line: 17,
      before: '            case ',
      after: ': printf("Goodbye\\n"); break;',
    ),
    PuzzleBlank(
      number: 3,
      line: 18,
      before: '            default: printf("',
      after: '!\\n");',
    ),
    PuzzleBlank(
      number: 4,
      line: 20,
      before: '    } while (choice ',
      after: ' 4);',
    ),
  ],
  answers: ['computeBill', '4', 'Invalid choice!', '!='],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code: 'case 2: computeBill(); break;',
      description: 'Choice 2 calculates the bills for all customers.',
    ),
    PuzzleExplanation(
      number: 2,
      code: 'case 4: printf("Goodbye\\n"); break;',
      description: 'Choice 4 prints a goodbye message and exits the menu.',
    ),
    PuzzleExplanation(
      number: 3,
      code: 'default: printf("Invalid choice!\\n");',
      description: 'The default case handles menu choices outside 1 through 4.',
    ),
    PuzzleExplanation(
      number: 4,
      code: '} while (choice != 4);',
      description: 'The menu repeats until the clerk chooses Exit.',
    ),
  ],
  hint:
      'Choice 2 computes bills, choice 4 exits, the default case handles invalid '
      'numbers, and != 4 keeps the loop running.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 5,
  completedMessage:
      'main.c now connects the water functions to a simple four-choice menu.',
);
