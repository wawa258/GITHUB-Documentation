import 'l1_t1_puzzle_data.dart';

const l9T4Puzzle = PuzzleData(
  id: 'L9-T4',
  taskNumber: 4,
  title: 'LEVEL 9 TASK 4',
  fileName: 'bus_functions.c',
  instruction: 'The code below has a bug. Identify and fix it so that it works correctly.',
  fixedLines: {
    1: 'void cancelSeat() {',
    2: '    int row, col;',
    3: '    printf("Row: ");',
    4: '    scanf("%d", &row);',
    5: '    printf("Seat: ");',
    6: '    scanf("%d", &col);',
    7: '    if (row < 1 || col < 1 || col > COLS) {',
    8: '        printf("Invalid seat.\\n");',
    9: '        return;',
    10: '    }',
    11: '    seats[row - 1][col - 1] = 0;',
    12: '    printf("Seat cancelled.\\n");',
    13: '}',
  },
  mode: PuzzleMode.findBug,
  removeFromPool: false,
  chips: [],
  blanks: [],
  answers: [],
  explanations: [
    PuzzleExplanation(
      number: 7,
      code: 'if (row < 1 || row > ROWS || col < 1 || col > COLS) {',
      description:
          'The condition checks lower bounds and the column upper bound, but '
          'it misses row > ROWS. Without that check, an invalid row can index '
          'outside the seat grid.',
    ),
  ],
  hint:
      'The current condition checks whether the row is too small but not '
      'whether it is larger than ROWS.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 5,
  completedMessage: 'cancelSeat() now validates both row and column limits before indexing the seat grid.',
  choices: [
    PuzzleChoice(
      label: 'A',
      output: 'if (row < 1 || row > ROWS || col < 1 || col > COLS) {',
    ),
    PuzzleChoice(label: 'B', output: 'if (row > 1 || col > 1) {'),
    PuzzleChoice(label: 'C', output: 'if (row == ROWS || col == COLS) {'),
  ],
  correctChoice: 'A',
  bugLine: 7,
);
