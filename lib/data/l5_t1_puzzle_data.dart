import 'l1_t1_puzzle_data.dart';

const l5T1Puzzle = PuzzleData(
  id: 'L5-T1',
  taskNumber: 1,
  title: 'LEVEL 5 TASK 1',
  fileName: 'library_functions.h',
  instruction: 'Try to put the code into the right place of this file.',
  fixedLines: {
    1: '// states count from 0: 0 is the first state, 1 is the second',
    4: 'struct Book {',
    5: '    int id;',
    6: '    char title[50];',
    7: '    char author[50];',
    9: '};',
    10: '',
    11: 'void addBook();',
    12: 'void viewBooks();',
    13: 'void borrowBook();',
    14: 'void returnBook();',
  },
  mode: PuzzleMode.drag,
  removeFromPool: false,
  chips: ['1', '0', 'status', 'state', 'bookStatus', '2'],
  blanks: [
    PuzzleBlank(number: 1, line: 2, before: '#define AVAILABLE ', after: ''),
    PuzzleBlank(number: 2, line: 3, before: '#define BORROWED ', after: ''),
    PuzzleBlank(number: 3, line: 8, before: '    int ', after: ';'),
  ],
  answers: ['0', '1', 'status'],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code: '#define AVAILABLE 0',
      description: 'AVAILABLE is the first state, represented by 0.',
    ),
    PuzzleExplanation(
      number: 2,
      code: '#define BORROWED 1',
      description: 'BORROWED is the second state, represented by 1.',
    ),
    PuzzleExplanation(
      number: 3,
      code: 'int status;',
      description: 'Each book stores whether it is AVAILABLE or BORROWED.',
    ),
  ],
  hint: 'AVAILABLE is 0, BORROWED is 1, and each book stores its state in status.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 6,
  completedMessage: 'The library header now names both book states and declares all four book jobs.',
);
