import 'l1_t1_puzzle_data.dart';

const l9T2Puzzle = PuzzleData(
  id: 'L9-T2',
  taskNumber: 2,
  title: 'LEVEL 9 TASK 2',
  fileName: 'bus_functions.c',
  instruction: 'Try to put the code into the right place of this file.',
  fixedLines: {
    1: 'int seats[ROWS][COLS];',
    2: '',
    3: 'void showSeats() {',
    4: '    for (int r = 0; r < ROWS; r++) {',
    6: '            if (seats[r][c] == 1)',
    7: '                printf("X");',
    8: '            else',
    10: '        }',
    12: '    }',
    13: '}',
  },
  mode: PuzzleMode.drag,
  removeFromPool: false,
  chips: ['COLS', 'ROWS', '0', '1', r'\n', r'\t'],
  blanks: [
    PuzzleBlank(
      number: 1,
      line: 5,
      before: '        for (int c = 0; c < ',
      after: '; c++) {',
    ),
    PuzzleBlank(
      number: 2,
      line: 9,
      before: '                printf("',
      after: '");',
    ),
    PuzzleBlank(number: 3, line: 11, before: '        printf("', after: '");'),
  ],
  answers: ['COLS', '0', r'\n'],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code: 'for (int c = 0; c < COLS; c++)',
      description:
          'The inner loop visits every seat column in the current row.',
    ),
    PuzzleExplanation(
      number: 2,
      code: 'printf("0");',
      description:
          'A free seat is stored as 0, so print 0 when it is not taken.',
    ),
    PuzzleExplanation(
      number: 3,
      code: 'printf("\\n");',
      description:
          'Print a newline after each row so the next row starts below.',
    ),
  ],
  hint:
      'The inner loop counts columns. Free seats print 0, and each row ends '
      'with a newline.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 5,
  completedMessage: 'showSeats() now prints the seat grid row by row, marking free seats with 0.',
);
