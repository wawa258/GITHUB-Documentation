import 'l1_t1_puzzle_data.dart';

const l9T3Puzzle = PuzzleData(
  id: 'L9-T3',
  taskNumber: 3,
  title: 'LEVEL 9 TASK 3',
  fileName: 'bus_functions.c',
  instruction: 'Read the code and predict what it prints.',
  fixedLines: {
    1: 'int seats[3][3] = {0};    // 3 rows, 3 seats, all free',
    2: 'seats[1][2] = 1;          // reserve row 2, seat 3 (counting from 0)',
    3: '',
    4: 'for (int r = 0; r < 3; r++) {',
    5: '    for (int c = 0; c < 3; c++) {',
    6: '        if (seats[r][c] == 1)',
    7: '            printf("X");',
    8: '        else',
    9: '            printf("0 ");',
    10: '    }',
    11: '    printf("\\n");',
    12: '}',
  },
  mode: PuzzleMode.predictOutput,
  removeFromPool: false,
  chips: [],
  blanks: [],
  answers: [],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code: '0 0 0\n0 0 X\n0 0 0',
      description:
          'The assignment sets seats[1][2] to 1: the second row, third seat. '
          'That position prints X; all other seats remain 0.',
    ),
  ],
  hint:
      'The first index is the row and the second is the seat. Both start at 0, '
      'so [1][2] is row 2, seat 3.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 5,
  completedMessage:
      'The reserved seat appears as X in the second row of the seat map.',
  choices: [
    PuzzleChoice(label: 'A', output: '0 0 0\n0 0 X\n0 0 0'),
    PuzzleChoice(label: 'B', output: '0 0 0\n0 X 0\n0 0 0'),
    PuzzleChoice(label: 'C', output: '0 0 0\n0 0 0\n0 0 X'),
    PuzzleChoice(label: 'D', output: '0 X 0\n0 0 0\n0 0 0'),
  ],
  correctChoice: 'A',
);
