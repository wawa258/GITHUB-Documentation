import 'l1_t1_puzzle_data.dart';

const l3T6Puzzle = PuzzleData(
  id: 'L3-T6',
  taskNumber: 6,
  title: 'LEVEL 3 TASK 6',
  fileName: 'main.c',
  instruction: 'Try to put the code into the right place of this file.',
  fixedLines: {
    1: '#include <stdio.h>',
    2: '#include "appointment_functions.h"',
    3: '',
    4: 'int main() {',
    5: '    int choice;',
    6: '',
    7: '    do {',
    8: '        printf("\\n1. Book\\n2. View\\n3. Search\\n4. Cancel\\n5. Exit\\n");',
    9: '        printf("Choice: ");',
    10: '        scanf("%d", &choice);',
    11: '        getchar();',
    12: '',
    13: '        switch (choice) {',
    16: '            case 3: searchAppointment(); break;',
    17: '            case 4: cancelAppointment(); break;',
    19: '            default: printf("Invalid choice!\\n");',
    20: '        }',
    22: '',
    23: '    return 0;',
    24: '}',
  },
  mode: PuzzleMode.drag,
  removeFromPool: false,
  chips: [
    'break;',
    'viewAppointments',
    '5',
    '!=',
    'continue',
    'viewAppointment',
    '4',
  ],
  blanks: [
    PuzzleBlank(
      number: 1,
      line: 14,
      before: '            case 1: bookAppointment(); ',
      after: '',
    ),
    PuzzleBlank(
      number: 2,
      line: 15,
      before: '            case 2: ',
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
  answers: ['break;', 'viewAppointments', '5', '!='],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code: 'case 1: bookAppointment(); break;',
      description:
          'break ends the selected case so execution does not fall through '
          'into the next menu choice.',
    ),
    PuzzleExplanation(
      number: 2,
      code: 'case 2: viewAppointments(); break;',
      description:
          'The function is named viewAppointments, matching the menu action, '
          'and break returns control to the loop.',
    ),
    PuzzleExplanation(
      number: 3,
      code: 'case 5: printf("Goodbye!\\n"); break;',
      description:
          'Exit is menu choice 5, so that case prints the goodbye message.',
    ),
    PuzzleExplanation(
      number: 4,
      code: '} while (choice != 5);',
      description:
          'The do-while loop repeats while the choice is not 5, showing the '
          'menu again after other choices.',
    ),
  ],
  hint:
      'Each case should end with break;, choice 2 calls viewAppointments(), '
      'Exit is choice 5, and the loop repeats while choice is not 5.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 6,
  completedMessage: 'main.c now loops through a five-choice menu and exits only when choice 5 is selected.',
);
