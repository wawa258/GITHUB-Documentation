import 'l1_t1_puzzle_data.dart';

const l6T2Puzzle = PuzzleData(
  id: 'L6-T2',
  taskNumber: 2,
  title: 'LEVEL 6 TASK 2',
  fileName: 'water_functions.c',
  instruction: 'Try to put the code into the right place of this file.',
  fixedLines: {
    1: 'void addCustomer() {',
    2: '    struct Customer c;',
    3: '    printf("Name: ");',
    4: '    fgets(c.name, sizeof(c.name), stdin);',
    5: '    c.name[strcspn(c.name, "\\n")] = \'\\0\';',
    6: '',
    7: '    printf("Previous reading: ");',
    9: '',
    10: '    printf("Current reading: ");',
    12: '',
    13: '    c.usage = c.current - c.previous;',
    14: '    c.bill = 0;',
    15: '    customers[customerCount] = c;',
    17: '}',
  },
  mode: PuzzleMode.drag,
  removeFromPool: false,
  chips: ['previous', 'current', 'usage', '++', '--', 'bill'],
  blanks: [
    PuzzleBlank(number: 1, line: 8, before: '    scanf("%f", &c.', after: ');'),
    PuzzleBlank(
      number: 2,
      line: 11,
      before: '    scanf("%f", &c.',
      after: ');',
    ),
    PuzzleBlank(number: 3, line: 16, before: '    customerCount', after: ';'),
  ],
  answers: ['previous', 'current', '++'],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code: 'scanf("%f", &c.previous);',
      description: 'The previous reading is saved in c.previous.',
    ),
    PuzzleExplanation(
      number: 2,
      code: 'scanf("%f", &c.current);',
      description: 'The current reading is saved in c.current.',
    ),
    PuzzleExplanation(
      number: 3,
      code: 'customerCount++;',
      description:
          'Saving one customer increases customerCount so later customers '
          'use the next free record.',
    ),
  ],
  hint:
      'Read the previous and current readings into their matching fields, '
      'then increment customerCount.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 5,
  completedMessage:
      'addCustomer() now saves both readings and calculates water usage.',
);
