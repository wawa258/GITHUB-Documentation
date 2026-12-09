import 'l1_t1_puzzle_data.dart';

const l10T1Puzzle = PuzzleData(
  id: 'L10-T1',
  taskNumber: 1,
  title: 'LEVEL 10 TASK 1',
  fileName: 'airplane_functions.h',
  instruction: 'Try to put the code into the right place of this file.',
  fixedLines: {
    1: '#define ROWS 6',
    2: '#define COLS 4',
    3: '#define BUSINESS_PRICE 5000.0',
    4: '// economy costs less than business: 2000',
    7: '    char name[50];',
    8: '    int row;',
    9: '    int col;',
    10: '    char seatClass;',
    11: '    float price;',
    12: '};',
    13: '',
    14: 'void showSeatMap();',
    15: 'void bookTicket();',
    16: 'void cancelTicket();',
  },
  mode: PuzzleMode.drag,
  removeFromPool: false,
  chips: ['2000.0', '7000.0', 'Ticket', 'Seat', 'saveFlight', 'saveFlights'],
  blanks: [
    PuzzleBlank(
      number: 1,
      line: 5,
      before: '#define ECONOMY_PRICE ',
      after: '',
    ),
    PuzzleBlank(number: 2, line: 6, before: 'struct ', after: ' {'),
    PuzzleBlank(number: 3, line: 17, before: 'void ', after: '();'),
  ],
  answers: ['2000.0', 'Ticket', 'saveFlight'],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code: '#define ECONOMY_PRICE 2000.0',
      description:
          'The comment identifies 2000 as the economy price, below the '
          'business price of 5000.',
    ),
    PuzzleExplanation(
      number: 2,
      code: 'struct Ticket {',
      description: 'Ticket is the record type that groups a passenger and their seat details.',
    ),
    PuzzleExplanation(
      number: 3,
      code: 'void saveFlight();',
      description: 'saveFlight is the fourth declared airplane function.',
    ),
  ],
  hint:
      'Use the economy price from the comment, name the record Ticket, and '
      'declare the saveFlight function.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 5,
  completedMessage: 'The airplane header now defines seat dimensions, ticket prices and functions.',
);
