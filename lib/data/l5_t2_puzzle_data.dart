import 'l1_t1_puzzle_data.dart';

const l5T2Puzzle = PuzzleData(
  id: 'L5-T2',
  taskNumber: 2,
  title: 'LEVEL 5 TASK 2',
  fileName: 'library_functions.c',
  instruction: 'Try to put the code into the right place of this file.',
  fixedLines: {
    1: 'void addBook() {',
    2: '    struct Book b;',
    3: '    b.id = bookCount + 1;',
    5: '',
    6: '    printf("Title: ");',
    8: '    b.title[strcspn(b.title, "\\n")] = \'\\0\';',
    9: '',
    10: '    printf("Author: ");',
    11: '    fgets(b.author, sizeof(b.author), stdin);',
    12: '    b.author[strcspn(b.author, "\\n")] = \'\\0\';',
    13: '',
    14: '    books[bookCount] = b;',
    15: '    bookCount++;',
    16: '}',
  },
  mode: PuzzleMode.drag,
  removeFromPool: false,
  chips: ['AVAILABLE', 'BORROWED', 'fgets', 'scanf', 'strcspn', 'strlen'],
  blanks: [
    PuzzleBlank(number: 1, line: 4, before: '    b.status = ', after: ';'),
    PuzzleBlank(
      number: 2,
      line: 7,
      before: '    ',
      after: '(b.title, sizeof(b.title), stdin);',
    ),
    PuzzleBlank(
      number: 3,
      line: 12,
      before: '    b.author[',
      after: '(b.author, "\\n")] = \'\\0\';',
    ),
  ],
  answers: ['AVAILABLE', 'fgets', 'strcspn'],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code: 'b.status = AVAILABLE;',
      description: 'Every newly added book starts on the shelf.',
    ),
    PuzzleExplanation(
      number: 2,
      code: 'fgets(b.title, sizeof(b.title), stdin);',
      description: 'fgets reads a whole title string safely.',
    ),
    PuzzleExplanation(
      number: 3,
      code: 'b.author[strcspn(b.author, "\\n")] = \'\\0\';',
      description: 'strcspn finds the Enter key so fgets input can remove it.',
    ),
  ],
  hint:
      'Set the new book to AVAILABLE, read its title with fgets, and trim '
      'the author newline with strcspn.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 6,
  completedMessage: 'addBook() now saves an ID, title and author and starts each book as AVAILABLE.',
);
