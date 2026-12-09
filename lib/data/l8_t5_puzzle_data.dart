import 'l1_t1_puzzle_data.dart';

const l8T5Puzzle = PuzzleData(
  id: 'L8-T5',
  taskNumber: 5,
  title: 'LEVEL 8 TASK 5',
  fileName: 'main.c',
  instruction: 'Try to put the code into the right place of this file.',
  fixedLines: {
    1: '#include <stdio.h>',
    2: '#include "hotel_functions.h"',
    3: '',
    4: 'int main() {',
    5: '    int choice;',
    6: '',
    7: '    do {',
    8: '        printf("\\n1. View Rooms\\n2. Reserve Room\\n3. Check Out\\n4. Exit\\n");',
    9: '        printf("Choice: ");',
    10: '        scanf("%d", &choice);',
    11: '        getchar();',
    12: '',
    13: '        switch (choice) {',
    15: '            case 2: reserveRoom(); break;',
    17: '            case 4: printf("Goodbye!\\n"); break;',
    18: '            default: printf("Invalid choice!\\n");',
    19: '        }',
    21: '',
    22: '    return 0;',
    23: '}',
  },
  mode: PuzzleMode.drag,
  removeFromPool: false,
  chips: [
    'viewRooms',
    'checkOut',
    '!=',
    '==',
    'reserveRoom',
    'viewRoom',
    'checkout',
  ],
  blanks: [
    PuzzleBlank(
      number: 1,
      line: 14,
      before: '            case 1: ',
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
      line: 20,
      before: '    } while (choice ',
      after: ' 4);',
    ),
  ],
  answers: ['viewRooms', 'checkOut', '!='],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code: 'case 1: viewRooms(); break;',
      description: 'Choice 1 shows the room list.',
    ),
    PuzzleExplanation(
      number: 2,
      code: 'case 3: checkOut(); break;',
      description: 'Choice 3 checks a guest out of the room.',
    ),
    PuzzleExplanation(
      number: 3,
      code: '} while (choice != 4);',
      description: 'The menu repeats until the staff member chooses Exit (4).',
    ),
  ],
  hint:
      'Choice 1 shows rooms, choice 3 checks out a guest, and the menu keeps '
      'running while the choice is not 4.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 5,
  completedMessage:
      'main.c now connects the hotel functions to a repeating front-desk menu.',
);
