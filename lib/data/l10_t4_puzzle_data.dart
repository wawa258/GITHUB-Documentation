import 'l1_t1_puzzle_data.dart';

const l10T4Puzzle = PuzzleData(
  id: 'L10-T4',
  taskNumber: 4,
  title: 'LEVEL 10 TASK 4',
  fileName: 'airplane_functions.c',
  instruction: 'Try to put the code into the right place of this file.',
  fixedLines: {
    1: 'void cancelTicket() {',
    2: '    int row, col;',
    3: '    printf("Row and seat: ");',
    4: '    scanf("%d %d", &row, &col);',
    5: '    getchar();',
    6: '',
    8: '        printf("Seat is already free.\\n");',
    9: '        return;',
    10: '    }',
    13: '}',
  },
  mode: PuzzleMode.drag,
  removeFromPool: false,
  chips: ['taken', 'tickets', '0', '1', 'cancelled', 'booked'],
  blanks: [
    PuzzleBlank(
      number: 1,
      line: 7,
      before: '    if (!',
      after: '[row - 1][col - 1]) {',
    ),
    PuzzleBlank(
      number: 2,
      line: 11,
      before: '    taken[row - 1][col - 1] = ',
      after: ';',
    ),
    PuzzleBlank(
      number: 3,
      line: 12,
      before: '    printf("Ticket ',
      after: '.\\n");',
    ),
  ],
  answers: ['taken', '0', 'cancelled'],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code: 'if (!taken[row - 1][col - 1])',
      description:
          'Check the taken grid first. If the seat is already free, there is '
          'no ticket to cancel.',
    ),
    PuzzleExplanation(
      number: 2,
      code: 'taken[row - 1][col - 1] = 0;',
      description: 'Set the seat back to 0 so it is available again.',
    ),
    PuzzleExplanation(
      number: 3,
      code: 'printf("Ticket cancelled.\\n");',
      description: 'Tell the passenger that their ticket was cancelled.',
    ),
  ],
  hint:
      'Check whether the seat is taken, set it back to 0, and report that the '
      'ticket was cancelled.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 5,
  completedMessage: 'cancelTicket() now checks and frees the selected seat.',
);
