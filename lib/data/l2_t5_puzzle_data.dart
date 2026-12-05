import 'l1_t1_puzzle_data.dart';

const l2T5Puzzle = PuzzleData(
  id: 'L2-T5',
  taskNumber: 5,
  title: 'LEVEL 2 TASK 5',
  fileName: 'main.c',
  instruction: 'Try to put the code into the right place of this file.',
  fixedLines: {
    1: '#include <stdio.h>',
    2: '#include "attendance_functions.h"',
    4: 'int main() {',
    5: '    int choice;',
    7: '    do {',
    9: '        printf("Choice: ");',
    10: '        scanf("%d", &choice);',
    11: '        getchar();',
    13: '        switch (choice) {',
    15: '            case 2: markAttendance(); break;',
    17: '            case 4: printf("Goodbye!\\n"); break;',
    18: '            default: printf("Invalid choice!\\n");',
    19: '        }',
    22: '    return 0;',
    23: '}',
  },
  mode: PuzzleMode.drag,
  removeFromPool: false,
  chips: [
    'Mark Attendance',
    'addStudent',
    'viewReport',
    '4',
    '3',
    'markAttendance',
    'addStudent',
    'Exit',
  ],
  blanks: [
    PuzzleBlank(
      number: 1,
      line: 8,
      before: '        printf("\\n1. Add Student\\n2. ',
      after: '\\n3. View Report\\n4. Exit\\n");',
    ),
    PuzzleBlank(
      number: 2,
      line: 14,
      before: '            case 1: ',
      after: '(); break;',
    ),
    PuzzleBlank(
      number: 3,
      line: 16,
      before: '            case 3: ',
      after: '(); break;',
    ),
    PuzzleBlank(
      number: 4,
      line: 20,
      before: '    } while (choice != ',
      after: ');',
    ),
  ],
  answers: ['Mark Attendance', 'addStudent', 'viewReport', '4'],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code: 'printf("\\n1. Add Student\\n2. Mark Attendance\\n3. View Report\\n4. Exit\\n");',
      description:
          'The menu lists the three attendance jobs and the Exit choice.',
    ),
    PuzzleExplanation(
      number: 2,
      code: 'case 1: addStudent(); break;',
      description: 'Menu choice 1 calls addStudent().',
    ),
    PuzzleExplanation(
      number: 3,
      code: 'case 3: viewReport(); break;',
      description: 'Menu choice 3 calls viewReport().',
    ),
    PuzzleExplanation(
      number: 4,
      code: '} while (choice != 4);',
      description: 'The menu repeats until Mr. Cruz chooses 4 to exit.',
    ),
  ],
  hint:
      'Put Mark Attendance in the menu, call addStudent for choice 1, '
      'viewReport for choice 3, and use 4 as the exit value.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 5,
  completedMessage:
      'main.c now gives Mr. Cruz a number menu for all attendance tasks.',
);
