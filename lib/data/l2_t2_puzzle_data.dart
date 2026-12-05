import 'l1_t1_puzzle_data.dart';

const l2T2Puzzle = PuzzleData(
  id: 'L2-T2',
  taskNumber: 2,
  title: 'LEVEL 2 TASK 2',
  fileName: 'attendance_functions.c',
  instruction:
      'Try to put the code into the right place of this file. '
      'Fill all four numbered blanks.',
  fixedLines: {
    1: 'void addStudent() {',
    2: '    printf("Student name: ");',
    5: '',
    6: '    // new students start as absent',
    9: '}',
  },
  mode: PuzzleMode.drag,
  removeFromPool: false,
  chips: ['stdin', 'stdout', 'strcspn', 'strlen', 'A', 'P', '++', '--'],
  blanks: [
    PuzzleBlank(
      number: 1,
      line: 3,
      before: '    fgets(students[studentCount], 50, ',
      after: ');',
    ),
    PuzzleBlank(
      number: 2,
      line: 4,
      before: '    students[studentCount][',
      after: '(students[studentCount], "\\n")] = \'\\0\';',
    ),
    PuzzleBlank(
      number: 3,
      line: 7,
      before: "    status[studentCount] = '",
      after: "';",
    ),
    PuzzleBlank(number: 4, line: 8, before: '    studentCount', after: ';'),
  ],
  answers: ['stdin', 'strcspn', 'A', '++'],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code: 'fgets(students[studentCount], 50, stdin);',
      description:
          'stdin makes fgets read the complete student name from the keyboard, '
          'including spaces.',
    ),
    PuzzleExplanation(
      number: 2,
      code: 'strcspn(students[studentCount], "\\n")',
      description:
          'strcspn finds the newline that fgets kept, so the assignment '
          'replaces it with the string terminator.',
    ),
    PuzzleExplanation(
      number: 3,
      code: "status[studentCount] = 'A';",
      description: 'A marks a newly added student as absent.',
    ),
    PuzzleExplanation(
      number: 4,
      code: 'studentCount++;',
      description: 'Increase the number of saved students after adding one.',
    ),
  ],
  hint:
      'Read from stdin, trim the newline with strcspn, mark a new student A '
      'for absent, then use ++ to increase studentCount.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 5,
  completedMessage:
      'addStudent now reads full names, trims the newline, and marks new '
      'students absent.',
);
