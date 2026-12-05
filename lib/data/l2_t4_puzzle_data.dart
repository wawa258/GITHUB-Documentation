import 'l1_t1_puzzle_data.dart';

const l2T4Puzzle = PuzzleData(
  id: 'L2-T4',
  taskNumber: 4,
  title: 'LEVEL 2 TASK 4',
  fileName: 'attendance_functions.c',
  instruction: 'The code below has a bug. Identify and fix it so that it works correctly.',
  fixedLines: {
    1: 'void markAttendance() {',
    2: '    for (int i = 0; i < studentCount; i++) {',
    3: '        char mark;',
    4: '        printf("%s (P/A): ", students[i]);',
    5: '        scanf(" %c", &mark);',
    6: "        if (mark != 'P' && mark != 'A') {",
    7: '            printf("Please type P or A: ");',
    8: '            scanf(" %c", &mark);',
    9: '        }',
    10: '        status[i] = mark;',
    11: '    }',
    12: '}',
  },
  mode: PuzzleMode.findBug,
  removeFromPool: false,
  chips: [],
  blanks: [],
  answers: [],
  explanations: [
    PuzzleExplanation(
      number: 6,
      code: "while (mark != 'P' && mark != 'A') {",
      description:
          'An if checks only once. A while loop keeps asking until mark is '
          'either P or A, so a second invalid letter cannot be saved.',
    ),
  ],
  hint: 'What happens if the player types a wrong letter twice?',
  reward: 1000,
  wrongAnswerPenalty: 1,
  hintPenalty: 0,
  levelTaskCount: 5,
  completedMessage:
      'markAttendance now keeps asking until each student is marked P or A.',
  choices: [
    PuzzleChoice(label: 'A', output: "while (mark != 'P' && mark != 'A') {"),
    PuzzleChoice(label: 'B', output: "if (mark != 'P' || mark != 'A') {"),
    PuzzleChoice(label: 'C', output: "if (mark == 'P' && mark == 'A') {"),
  ],
  correctChoice: 'A',
  bugLine: 6,
);
