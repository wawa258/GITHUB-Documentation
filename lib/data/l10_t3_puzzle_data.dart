import 'l1_t1_puzzle_data.dart';

const l10T3Puzzle = PuzzleData(
  id: 'L10-T3',
  taskNumber: 3,
  title: 'LEVEL 10 TASK 3',
  fileName: 'airplane_functions.c',
  instruction: 'Read the code and predict what it prints.',
  fixedLines: {
    1: 'int taken[3][3] = {0};',
    2: 'taken[0][1] = 1;',
    3: 'taken[2][0] = 1;',
    4: '',
    5: 'for (int r = 0; r < 3; r++) {',
    6: '    printf("Row %d: ", r + 1);',
    7: '    for (int c = 0; c < 3; c++) {',
    8: '        if (taken[r][c] == 1)',
    9: '            printf("X ");',
    10: '        else',
    11: '            printf(". ");',
    12: '    }',
    13: '    printf("\\n");',
    14: '}',
  },
  mode: PuzzleMode.predictOutput,
  removeFromPool: false,
  chips: [],
  blanks: [],
  answers: [],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code: 'Row 1: . X .\nRow 2: . . .\nRow 3: X . .',
      description:
          'Rows are labeled r + 1, so labels start at 1. taken[0][1] marks '
          'the second seat in row 1, and taken[2][0] marks the first seat in row 3.',
    ),
  ],
  hint:
      'The first index is the row and the second is the seat. The displayed '
      'row number is r + 1.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 5,
  completedMessage:
      'showSeatMap() now labels rows and marks sold seats with X.',
  choices: [
    PuzzleChoice(
      label: 'A',
      output: 'Row 1: . X .\nRow 2: . . .\nRow 3: X . .',
    ),
    PuzzleChoice(
      label: 'B',
      output: 'Row 1: X . .\nRow 2: . . .\nRow 3: . X .',
    ),
    PuzzleChoice(
      label: 'C',
      output: 'Row 0: . X .\nRow 1: . . .\nRow 2: X . .',
    ),
    PuzzleChoice(
      label: 'D',
      output: 'Row 1: . X .\nRow 2: X . .\nRow 3: . . .',
    ),
  ],
  correctChoice: 'A',
);
