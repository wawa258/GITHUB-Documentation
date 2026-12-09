import 'l1_t1_puzzle_data.dart';

const l5T6Puzzle = PuzzleData(
  id: 'L5-T6',
  taskNumber: 6,
  title: 'LEVEL 5 TASK 6',
  fileName: 'main.c',
  instruction: 'Try to put the code into the right place of this file.',
  fixedLines: {
    1: '#include <stdio.h>',
    2: '#include "library_functions.h"',
    3: '',
    4: 'int main() {',
    5: '    int choice;',
    6: '',
    7: '    do {',
    8: '        printf("\\n1. Add Book\\n2. View Books\\n3. Borrow\\n4. Return\\n5. Exit\\n");',
    9: '        printf("Choice: ");',
    10: '        scanf("%d", &choice);',
    11: '        getchar();',
    12: '',
    13: '        switch (choice) {',
    14: '            case 1: addBook(); break;',
    17: '            case 4: returnBook(); break;',
    19: '            default: printf("Invalid choice\\n");',
    20: '        }',
    23: '    return 0;',
    24: '}',
  },
  mode: PuzzleMode.drag,
  removeFromPool: false,
  chips: ['viewBooks', 'borrowBook', 'returnBook', '5', '!=', '==', 'viewBook'],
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
  answers: ['viewBooks', 'borrowBook', '5', '!='],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code: 'case 2: viewBooks(); break;',
      description: 'Choice 2 opens the complete book list.',
    ),
    PuzzleExplanation(
      number: 2,
      code: 'case 3: borrowBook(); break;',
      description: 'Choice 3 calls borrowBook to lend an available book.',
    ),
    PuzzleExplanation(
      number: 3,
      code: 'case 5: printf("Goodbye!\\n"); break;',
      description: 'Choice 5 exits the menu after printing a goodbye message.',
    ),
    PuzzleExplanation(
      number: 4,
      code: '} while (choice != 5);',
      description: 'The menu repeats while the selected choice is not Exit.',
    ),
  ],
  hint:
      'Choice 2 calls viewBooks, choice 3 calls borrowBook, choice 5 exits, '
      'and != 5 keeps the menu running.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 6,
  completedMessage:
      'main.c now connects all four library functions to a repeating menu.',
);
