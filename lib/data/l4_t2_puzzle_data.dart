import 'l1_t1_puzzle_data.dart';

const l4T2Puzzle = PuzzleData(
  id: 'L4-T2',
  taskNumber: 2,
  title: 'LEVEL 4 TASK 2',
  fileName: 'grade_functions.c',
  instruction: 'Try to put the code into the right place of this file.',
  fixedLines: {
    1: 'void addGrades() {',
    2: '    struct Student s;',
    3: '    printf("Name: ");',
    4: '    fgets(s.name, sizeof(s.name), stdin);',
    5: "    s.name[strcspn(s.name, \"\\n\")] = '\\0';",
    6: '',
    7: '    for (int i = 0; i < 3; i++) {',
    8: '        printf("Grade %d: ", i + 1);',
    10: '    }',
    11: '    getchar();',
    12: '',
    13: '    s.average = computeAverage(s.grades[0], s.grades[1], s.grades[2]);',
    14: '    students[studentCount] = s;',
    16: '}',
    17: '',
    18: 'float computeAverage(float a, float b, float c) {',
    20: '}',
  },
  mode: PuzzleMode.drag,
  removeFromPool: false,
  chips: ['%f', '%d', '%s', '++', '--', '/', '*', '%'],
  blanks: [
    PuzzleBlank(
      number: 1,
      line: 9,
      before: '        scanf("',
      after: '", &s.grades[i]);',
    ),
    PuzzleBlank(number: 2, line: 15, before: '    studentCount', after: ';'),
    PuzzleBlank(
      number: 3,
      line: 19,
      before: '    return (a + b + c) ',
      after: ' 3;',
    ),
  ],
  answers: ['%f', '++', '/'],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code: 'scanf("%f", &s.grades[i]);',
      description:
          'Grades are floats, so scanf uses %f to read decimal values.',
    ),
    PuzzleExplanation(
      number: 2,
      code: 'studentCount++;',
      description: 'The student count goes up by one after saving the record.',
    ),
    PuzzleExplanation(
      number: 3,
      code: 'return (a + b + c) / 3;',
      description: 'The average is the sum of the three grades divided by 3.',
    ),
  ],
  hint:
      'Read float grades with %f, increment studentCount with ++, and divide '
      'the grade sum by 3.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 5,
  completedMessage:
      'addGrades() now reads three decimal grades, saves the student, and '
      'calculates the average.',
);
