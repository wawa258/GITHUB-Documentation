import 'l1_t1_puzzle_data.dart';

const l9T1Puzzle = PuzzleData(
  id: 'L9-T1',
  taskNumber: 1,
  title: 'LEVEL 9 TASK 1',
  fileName: 'bus_functions.h',
  instruction: 'Try to put the code into the right place of this file.',
  fixedLines: {1: '#define ROWS 10', 3: '', 4: 'void showSeats();'},
  mode: PuzzleMode.drag,
  removeFromPool: false,
  chips: ['COLS', 'COL', 'reserveSeat', 'reserveSeats', 'void', 'int', '10'],
  blanks: [
    PuzzleBlank(number: 1, line: 2, before: '#define ', after: ' 4'),
    PuzzleBlank(number: 2, line: 5, before: 'void ', after: '();'),
    PuzzleBlank(number: 3, line: 6, before: '', after: ' cancelSeat();'),
  ],
  answers: ['COLS', 'reserveSeat', 'void'],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code: '#define COLS 4',
      description: 'The bus has four seats per row, so the column count is 4.',
    ),
    PuzzleExplanation(
      number: 2,
      code: 'void reserveSeat();',
      description:
          'reserveSeat is one of the bus functions and returns nothing.',
    ),
    PuzzleExplanation(
      number: 3,
      code: 'void cancelSeat();',
      description: 'cancelSeat also returns nothing, so its declaration starts with void.',
    ),
  ],
  hint:
      'There are four seats in each row, and reserveSeat and cancelSeat do '
      'not return a value.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 5,
  completedMessage: 'The bus header now defines its seat grid and declares the seat functions.',
);
