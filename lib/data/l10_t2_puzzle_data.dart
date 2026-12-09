import 'l1_t1_puzzle_data.dart';

const l10T2Puzzle = PuzzleData(
  id: 'L10-T2',
  taskNumber: 2,
  title: 'LEVEL 10 TASK 2',
  fileName: 'airplane_functions.c',
  instruction: 'Try to put the code into the right place of this file.',
  fixedLines: {
    1: 'void bookTicket() {',
    2: '    struct Ticket t;',
    3: '    printf("Passenger name: ");',
    4: '    fgets(t.name, sizeof(t.name), stdin);',
    5: '    t.name[strcspn(t.name, "\\n")] = \'\\0\';',
    6: '',
    7: '    printf("Row and seat: ");',
    8: '    scanf("%d %d", &t.row, &t.col);',
    9: '    printf("Class (B/E): ");',
    10: '    scanf(" %c", &t.seatClass);',
    11: '    getchar();',
    13: '        t.price = BUSINESS_PRICE;',
    14: '    else',
    16: '',
    18: '    tickets[ticketCount++] = t;',
    19: '}',
  },
  mode: PuzzleMode.drag,
  removeFromPool: false,
  chips: ['B', 'E', 'ECONOMY_PRICE', 'BUSINESS_PRICE', '1', '0', 'ECONOMY'],
  blanks: [
    PuzzleBlank(
      number: 1,
      line: 12,
      before: '    if (t.seatClass == \'',
      after: '\') {',
    ),
    PuzzleBlank(number: 2, line: 15, before: '        t.price = ', after: ';'),
    PuzzleBlank(
      number: 3,
      line: 17,
      before: '    taken[t.row - 1][t.col - 1] = ',
      after: ';',
    ),
  ],
  answers: ['B', 'ECONOMY_PRICE', '1'],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code: "if (t.seatClass == 'B') {",
      description: 'B identifies a business-class ticket.',
    ),
    PuzzleExplanation(
      number: 2,
      code: 't.price = ECONOMY_PRICE;',
      description: 'Tickets in any non-business class use the economy price.',
    ),
    PuzzleExplanation(
      number: 3,
      code: 'taken[t.row - 1][t.col - 1] = 1;',
      description: 'Set the selected seat to 1 so it is marked as taken.',
    ),
  ],
  hint:
      'Business class is marked B. Otherwise use ECONOMY_PRICE, then set the '
      'selected seat to 1.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 5,
  completedMessage: 'bookTicket() now assigns the class price and marks the chosen seat as taken.',
);
