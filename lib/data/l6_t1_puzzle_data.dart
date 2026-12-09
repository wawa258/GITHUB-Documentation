import 'l1_t1_puzzle_data.dart';

const l6T1Puzzle = PuzzleData(
  id: 'L6-T1',
  taskNumber: 1,
  title: 'LEVEL 6 TASK 1',
  fileName: 'water_functions.h',
  instruction: 'Try to put the code into the right place of this file.',
  fixedLines: {
    3: '#define RATE_MID 20.0',
    4: '#define RATE_HIGH 30.0',
    5: '',
    6: 'struct Customer {',
    7: '    char name[50];',
    8: '    float previous;',
    9: '    float current;',
    11: '    float bill;',
    12: '};',
    13: '',
    14: 'void addCustomer();',
    15: 'void computeBill();',
  },
  mode: PuzzleMode.drag,
  removeFromPool: false,
  chips: ['#define', '#include', 'usage', 'previous', 'viewBills', 'viewBill'],
  blanks: [
    PuzzleBlank(number: 1, line: 1, before: '', after: ' RATE_LOW 15.0'),
    PuzzleBlank(number: 2, line: 10, before: '    float ', after: ';'),
    PuzzleBlank(number: 3, line: 16, before: 'void ', after: '();'),
  ],
  answers: ['#define', 'usage', 'viewBills'],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code: '#define RATE_LOW 15.0',
      description:
          '#define names the low water rate as RATE_LOW so it can be reused.',
    ),
    PuzzleExplanation(
      number: 2,
      code: 'float usage;',
      description:
          'The Customer struct stores usage as current minus previous.',
    ),
    PuzzleExplanation(
      number: 3,
      code: 'void viewBills();',
      description:
          'viewBills is the declared function that shows customer bills.',
    ),
  ],
  hint:
      'Use #define for the named rate, usage for the customer’s water usage, '
      'and viewBills for the final function.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 5,
  completedMessage: 'The water header now stores named rates and the customer billing fields.',
);
