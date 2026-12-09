import 'l1_t1_puzzle_data.dart';

const l7T2Puzzle = PuzzleData(
  id: 'L7-T2',
  taskNumber: 2,
  title: 'LEVEL 7 TASK 2',
  fileName: 'inventory_functions.c',
  instruction: 'Try to put the code into the right place of this file.',
  fixedLines: {
    1: 'void addItem() {',
    2: '    struct Item it;',
    3: '    printf("Name: ");',
    4: '    fgets(it.name, sizeof(it.name), stdin);',
    5: '    it.name[strcspn(it.name, "\\n")] = \'\\0\';',
    6: '',
    7: '    printf("Quantity: ");',
    9: '',
    10: '    printf("Price: ");',
    12: '    getchar();',
    13: '    items[itemCount] = it;',
  },
  mode: PuzzleMode.drag,
  removeFromPool: false,
  chips: ['d', 'f', 's', 'c', '++', '--', 'n'],
  blanks: [
    PuzzleBlank(
      number: 1,
      line: 8,
      before: '    scanf("%',
      after: '", &it.quantity);',
    ),
    PuzzleBlank(
      number: 2,
      line: 11,
      before: '    scanf("%',
      after: '", &it.price);',
    ),
    PuzzleBlank(number: 3, line: 14, before: '    itemCount', after: ';'),
  ],
  answers: ['d', 'f', '++'],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code: 'scanf("%d", &it.quantity);',
      description: 'Quantity is an integer, so scanf uses %d.',
    ),
    PuzzleExplanation(
      number: 2,
      code: 'scanf("%f", &it.price);',
      description: 'Price is a float, so scanf uses %f.',
    ),
    PuzzleExplanation(
      number: 3,
      code: 'itemCount++;',
      description:
          'Increasing itemCount moves the next item into the next free record.',
    ),
  ],
  hint:
      'Use %d for an integer quantity, %f for a decimal price, and ++ to '
      'advance itemCount.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 6,
  completedMessage:
      'addItem() now records a name, whole-number quantity and decimal price.',
);
