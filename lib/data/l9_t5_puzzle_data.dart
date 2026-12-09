import 'l1_t1_puzzle_data.dart';

const l9T5Puzzle = PuzzleData(
  id: 'L9-T5',
  taskNumber: 5,
  title: 'LEVEL 9 TASK 5',
  fileName: 'main.c',
  instruction: 'Try to put the code into the right place of this file.',
  fixedLines: {
    1: '#include <stdio.h>',
    2: '#include "bus_functions.h"',
    3: '',
    4: 'int main() {',
    5: '    int choice;',
    6: '',
    7: '    do {',
    8: '        printf("\\n1. Show Seats\\n2. Reserve Seat\\n3. Cancel Seat\\n4. Exit\\n");',
    9: '        printf("Choice: ");',
    10: '        scanf("%d", &choice);',
    11: '        getchar();',
    12: '',
    13: '        switch (choice) {',
    14: '            case 1: showSeats(); break;',
    18: '            default: printf("Invalid choice!\\n");',
    19: '        }',
    21: '        return 0;',
    22: '}',
  },
  mode: PuzzleMode.drag,
  removeFromPool: false,
  chips: ['reserveSeat', 'cancelSeat', '4', '!=', '==', 'showSeats', '3'],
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
      line: 17,
      before: '            case ',
      after: ': printf("Goodbye!\\n"); break;',
    ),
    PuzzleBlank(
      number: 4,
      line: 20,
      before: '    } while (choice ',
      after: ' 4);',
    ),
  ],
  answers: ['reserveSeat', 'cancelSeat', '4', '!='],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code: 'case 2: reserveSeat(); break;',
      description: 'Choice 2 reserves the selected seat.',
    ),
    PuzzleExplanation(
      number: 2,
      code: 'case 3: cancelSeat(); break;',
      description: 'Choice 3 cancels a seat reservation.',
    ),
    PuzzleExplanation(
      number: 3,
      code: 'case 4: printf("Goodbye!\\n"); break;',
      description: 'Choice 4 exits the seat system.',
    ),
    PuzzleExplanation(
      number: 4,
      code: '} while (choice != 4);',
      description: 'The menu repeats while the choice is not Exit.',
    ),
  ],
  hint:
      'Choice 2 reserves a seat, choice 3 cancels one, Exit is 4, and != 4 '
      'keeps the menu running.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 5,
  completedMessage:
      'main.c now connects the bus seat functions to a repeating menu.',
);
