import 'l1_t1_puzzle_data.dart';

const l7T6Puzzle = PuzzleData(
  id: 'L7-T6',
  taskNumber: 6,
  title: 'LEVEL 7 TASK 6',
  fileName: 'main.c',
  instruction: 'Try to put the code into the right place of this file.',
  fixedLines: {
    1: '#include <stdio.h>',
    2: '#include "inventory_functions.h"',
    3: '',
    4: 'int main() {',
    5: '    int choice;',
    6: '',
    7: '    do {',
    8: '        printf("\\n1. Add Item\\n2. View Items\\n3. Update Stock\\n4. Low-Stock Alert\\n5. Exit\\n");',
    9: '        printf("Choice: ");',
    10: '        scanf("%d", &choice);',
    11: '        getchar();',
    12: '',
    13: '        switch (choice) {',
    14: '            case 1: addItem(); break;',
    16: '            case 3: updateStock(); break;',
    17: '            case 4: lowStockAlert(); break;',
    19: '            default: printf("Invalid choice!\\n");',
    20: '        }',
    21: '    } while (choice ',
    22: '',
    23: '    return 0;',
    24: '}',
  },
  mode: PuzzleMode.drag,
  removeFromPool: false,
  chips: ['viewItems', 'updateStock', '5', '!=', '==', 'viewItem', 'addItem'],
  blanks: [
    PuzzleBlank(
      number: 1,
      line: 15,
      before: '            case 2: ',
      after: '(); break;',
    ),
    PuzzleBlank(
      number: 2,
      line: 16,
      before: '            case 3: ',
      after: '(); break;',
    ),
    PuzzleBlank(
      number: 3,
      line: 18,
      before: '            case ',
      after: ': printf("Goodbye!\\n"); break;',
    ),
    PuzzleBlank(
      number: 4,
      line: 21,
      before: '    } while (choice ',
      after: ' 5);',
    ),
  ],
  answers: ['viewItems', 'updateStock', '5', '!='],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code: 'case 2: viewItems(); break;',
      description: 'Choice 2 displays the inventory list.',
    ),
    PuzzleExplanation(
      number: 2,
      code: 'case 3: updateStock(); break;',
      description: 'Choice 3 changes the quantity for an item.',
    ),
    PuzzleExplanation(
      number: 3,
      code: 'case 5: printf("Goodbye!\\n"); break;',
      description: 'Choice 5 is Exit.',
    ),
    PuzzleExplanation(
      number: 4,
      code: '} while (choice != 5);',
      description: 'The menu repeats until the user chooses 5 to exit.',
    ),
  ],
  hint:
      'Choice 2 views items, choice 3 updates stock, Exit is 5, and != 5 '
      'keeps the menu repeating.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 6,
  completedMessage:
      'main.c now connects the inventory actions to a repeating menu.',
);
