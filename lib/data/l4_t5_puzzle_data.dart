import 'l1_t1_puzzle_data.dart';

const l4T5Puzzle = PuzzleData(
  id: 'L4-T5',
  taskNumber: 5,
  title: 'LEVEL 4 TASK 5',
  fileName: 'main.c',
  instruction: 'Try to put the code into the right place of this file.',
  fixedLines: {
    1: '#include <stdio.h>',
    2: '#include "grade_functions.h"',
    3: '',
    4: 'int main() {',
    5: '    int choice;',
    6: '',
    7: '    do {',
    9: '        printf("Choice: ");',
    10: '        scanf("%d", &choice);',
    11: '        getchar();',
    12: '',
    13: '        switch (choice) {',
    14: '            case 1: addGrades(); break;',
    17: '            case 4: printf("Goodbye!\\n"); break;',
    18: '            default: printf("Invalid choice!\\n");',
    19: '        }',
    22: '',
    23: '    return 0;',
    24: '}',
  },
  mode: PuzzleMode.drag,
  removeFromPool: false,
  chips: [
    'Class Summary',
    'viewGrades',
    'showSummary',
    '!=',
    '==',
    'addGrades',
    'Summary',
  ],
  blanks: [
    PuzzleBlank(
      number: 1,
      line: 8,
      before: '        printf("\\n1. Add Grades\\n2. View Grades\\n3. ',
      after: '\\n4. Exit\\n");',
    ),
    PuzzleBlank(
      number: 2,
      line: 15,
      before: '            case 2: ',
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
      line: 21,
      before: '    } while (choice ',
      after: ' 4);',
    ),
  ],
  answers: ['Class Summary', 'viewGrades', 'showSummary', '!='],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code: 'printf("\\n1. Add Grades\\n2. View Grades\\n3. Class Summary\\n4. Exit\\n");',
      description: 'Class Summary is the third menu label, between View Grades and Exit.',
    ),
    PuzzleExplanation(
      number: 2,
      code: 'case 2: viewGrades(); break;',
      description: 'Choice 2 calls viewGrades() to display student averages.',
    ),
    PuzzleExplanation(
      number: 3,
      code: 'case 3: showSummary(); break;',
      description:
          'Choice 3 calls showSummary() to print the class average, highest '
          'and lowest.',
    ),
    PuzzleExplanation(
      number: 4,
      code: '} while (choice != 4);',
      description:
          'The menu repeats while the choice is not 4, the Exit option.',
    ),
  ],
  hint:
      'Put Class Summary in menu option 3, use viewGrades for case 2, '
      'showSummary for case 3, and repeat while the choice is not 4.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 5,
  completedMessage:
      'main.c now connects addGrades, viewGrades, and showSummary in a '
      'menu that repeats until Exit.',
);
