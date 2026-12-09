import 'l1_t1_puzzle_data.dart';

const l5T4Puzzle = PuzzleData(
  id: 'L5-T4',
  taskNumber: 4,
  title: 'LEVEL 5 TASK 4',
  fileName: 'library_functions.c',
  instruction: 'Try to put the code into the right place of this file.',
  fixedLines: {
    1: 'void borrowBook() {',
    2: '    int id;',
    3: '    printf("Book ID: ");',
    4: '    scanf("%d", &id);',
    5: '    getchar();',
    6: '',
    7: '    for (int i = 0; i < bookCount; i++) {',
    8: '        if (books[i].id == id) {',
    12: '                printf("Book borrowed\\n");',
    13: '            } else {',
    15: '            }',
    16: '            return;',
    17: '        }',
    18: '    }',
    19: '    printf("Book not found.\\n");',
    20: '}',
  },
  mode: PuzzleMode.drag,
  removeFromPool: false,
  chips: [
    'AVAILABLE',
    'BORROWED',
    'not available',
    'available',
    'continue',
    'return',
  ],
  blanks: [
    PuzzleBlank(
      number: 1,
      line: 9,
      before: '            if (books[i].status == ',
      after: ') {',
    ),
    PuzzleBlank(
      number: 2,
      line: 11,
      before: '                books[i].status = ',
      after: ';',
    ),
    PuzzleBlank(
      number: 3,
      line: 14,
      before: '                printf("Book is ',
      after: '.\\n");',
    ),
  ],
  answers: ['AVAILABLE', 'BORROWED', 'not available'],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code: 'if (books[i].status == AVAILABLE)',
      description: 'Only an AVAILABLE book can be lent to a student.',
    ),
    PuzzleExplanation(
      number: 2,
      code: 'books[i].status = BORROWED;',
      description: 'A successful loan changes the book state to BORROWED.',
    ),
    PuzzleExplanation(
      number: 3,
      code: 'printf("Book is not available.\\n");',
      description: 'If a matching book is already borrowed, the function reports that it is unavailable.',
    ),
  ],
  hint:
      'Check for AVAILABLE first, change a successful loan to BORROWED, '
      'and otherwise print not available.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 6,
  completedMessage: 'borrowBook() now lends only AVAILABLE books and prevents duplicate loans.',
);
