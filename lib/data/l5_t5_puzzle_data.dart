import 'l1_t1_puzzle_data.dart';

const l5T5Puzzle = PuzzleData(
  id: 'L5-T5',
  taskNumber: 5,
  title: 'LEVEL 5 TASK 5',
  fileName: 'library_functions.c',
  instruction: 'The code below has a bug. Identify and fix it so that it works correctly.',
  fixedLines: {
    1: 'void returnBook() {',
    2: '    int id;',
    3: '    printf("Book ID: ");',
    4: '    scanf("%d", &id);',
    5: '    for (int i = 0; i < bookCount; i++) {',
    6: '        if (books[i].id == id) {',
    7: '            books[i].status = BORROWED;',
    8: '            printf("Book returned\\n");',
    9: '            return;',
    10: '        }',
    11: '    }',
    12: '    printf("Book not found.\\n");',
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
      code: 'books[i].status = AVAILABLE;',
      description:
          'A returned book goes back on the shelf, so it must become AVAILABLE '
          'instead of remaining BORROWED.',
    ),
  ],
  hint:
      'When a book comes back, where does it go? It belongs on the shelf, '
      'so the status becomes AVAILABLE.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 6,
  completedMessage:
      'returnBook() now puts returned books back into the AVAILABLE state.',
  choices: [
    PuzzleChoice(label: 'A', output: 'books[i].status = AVAILABLE;'),
    PuzzleChoice(label: 'B', output: 'books[i].id = AVAILABLE;'),
    PuzzleChoice(label: 'C', output: 'bookCount--;'),
  ],
  correctChoice: 'A',
  bugLine: 7,
);
