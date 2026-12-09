import 'l1_t1_puzzle_data.dart';

const l8T4Puzzle = PuzzleData(
  id: 'L8-T4',
  taskNumber: 4,
  title: 'LEVEL 8 TASK 4',
  fileName: 'hotel_functions.c',
  instruction: 'The code below has a bug. Identify and fix it so that it works correctly.',
  fixedLines: {
    1: 'void checkOut() {',
    2: '    int num;',
    3: '    printf("Room number: ");',
    4: '    scanf("%d", &num);',
    5: '    float bill = rooms[num - 1].nights + rooms[num - 1].rate;',
    6: '    printf("Total bill: %.2f\\n", bill);',
    7: '    rooms[num - 1].occupied = 0;',
    8: '}',
  },
  mode: PuzzleMode.findBug,
  removeFromPool: false,
  chips: [],
  blanks: [],
  answers: [],
  explanations: [
    PuzzleExplanation(
      number: 5,
      code: 'float bill = rooms[num - 1].nights * rooms[num - 1].rate;',
      description:
          'The total bill is the nightly rate multiplied by the number of '
          'nights. Three nights at 1000 per night costs 3000.',
    ),
  ],
  hint:
      'Three nights at 1000 per night should be 3000. Use the operation that '
      'repeats the nightly rate for each night.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 5,
  completedMessage: 'checkOut() now calculates the total from nights multiplied by the room rate.',
  choices: [
    PuzzleChoice(
      label: 'A',
      output: 'float bill = rooms[num - 1].nights * rooms[num - 1].rate;',
    ),
    PuzzleChoice(
      label: 'B',
      output: 'float bill = rooms[num - 1].nights - rooms[num - 1].rate;',
    ),
    PuzzleChoice(
      label: 'C',
      output: 'float bill = rooms[num - 1].nights / rooms[num - 1].rate;',
    ),
  ],
  correctChoice: 'A',
  bugLine: 5,
);
