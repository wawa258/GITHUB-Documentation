import 'l1_t1_puzzle_data.dart';

const l5T3Puzzle = PuzzleData(
  id: 'L5-T3',
  taskNumber: 3,
  title: 'LEVEL 5 TASK 3',
  fileName: 'library_functions.c',
  instruction: 'Read the code and predict what it prints.',
  fixedLines: {
    1: '// books:',
    2: '// 1  "C Basics"    status = 0  (AVAILABLE is 0)',
    3: '// 2  "Pointers"    status = 1  (BORROWED is 1)',
    4: '// 3  "Arrays"      status = 0',
    5: '// bookCount = 3',
    6: '',
    7: 'void viewBooks() {',
    8: '    for (int i = 0; i < bookCount; i++) {',
    9: '        printf("%d. %s - ", books[i].id, books[i].title);',
    10: '        if (books[i].status == AVAILABLE)',
    11: '            printf("Available\\n");',
    12: '        else',
    13: '            printf("Borrowed\\n");',
    14: '    }',
    15: '}',
  },
  mode: PuzzleMode.predictOutput,
  removeFromPool: false,
  chips: [],
  blanks: [],
  answers: [],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code:
          '1. C Basics - Available\n'
          '2. Pointers - Borrowed\n'
          '3. Arrays - Available',
      description:
          'Book 1 and book 3 have status 0, so they print Available. '
          'Book 2 has status 1, so it prints Borrowed.',
    ),
  ],
  hint:
      'Check each status number in order. Status 0 means AVAILABLE and '
      'status 1 means BORROWED.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 6,
  completedMessage:
      'viewBooks() now shows each book title with its current availability.',
  choices: [
    PuzzleChoice(
      label: 'A',
      output:
          '1. C Basics - Available\n'
          '2. Pointers - Available\n'
          '3. Arrays - Available',
    ),
    PuzzleChoice(
      label: 'B',
      output:
          '1. C Basics - Available\n'
          '2. Pointers - Borrowed\n'
          '3. Arrays - Available',
    ),
    PuzzleChoice(
      label: 'C',
      output:
          '1. C Basics - Borrowed\n'
          '2. Pointers - Available\n'
          '3. Arrays - Borrowed',
    ),
    PuzzleChoice(label: 'D', output: '2. Pointers - Borrowed'),
  ],
  correctChoice: 'B',
);
