import 'l1_t1_puzzle_data.dart';

const l10T5Puzzle = PuzzleData(
  id: 'L10-T5',
  taskNumber: 5,
  title: 'LEVEL 10 TASK 5',
  fileName: 'airplane_functions.c',
  instruction: 'The code below has a bug. Identify and fix it so that it works correctly.',
  fixedLines: {
    1: 'void saveFlight() {',
    2: '    FILE *f = fopen("flight.txt", "r");',
    3: '    for (int i = 0; i < ticketCount; i++) {',
    4: '        fprintf(f, "%s %d %d %c %.2f\\n", tickets[i].name,',
    5: '                tickets[i].row, tickets[i].col,',
    6: '                tickets[i].seatClass, tickets[i].price);',
    7: '    }',
    8: '    fclose(f);',
    9: '    printf("Flight saved.\\n");',
    10: '}',
  },
  mode: PuzzleMode.findBug,
  removeFromPool: false,
  chips: [],
  blanks: [],
  answers: [],
  explanations: [
    PuzzleExplanation(
      number: 2,
      code: 'FILE *f = fopen("flight.txt", "w");',
      description:
          'The function writes tickets using fprintf, so the file must be '
          'opened in write mode. Read mode does not allow writing.',
    ),
  ],
  hint: 'The function writes ticket data to the file. Which fopen mode allows writing?',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 5,
  completedMessage: 'saveFlight() now opens the flight file in write mode before saving tickets.',
  choices: [
    PuzzleChoice(label: 'A', output: 'FILE *f = fopen("flight.txt", "w");'),
    PuzzleChoice(label: 'B', output: 'FILE *f = fopen("flight.txt", "r");'),
    PuzzleChoice(label: 'C', output: 'FILE *f = fopen("flight.txt", "x");'),
  ],
  correctChoice: 'A',
  bugLine: 2,
);
