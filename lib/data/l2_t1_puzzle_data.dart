import 'l1_t1_puzzle_data.dart';

const l2T1Puzzle = PuzzleData(
  id: 'L2-T1',
  taskNumber: 1,
  title: 'LEVEL 2 TASK 1',
  fileName: 'attendance_functions.h',
  instruction:
      'Try to put the code into the right place of this file. '
      'Fill all three numbered blanks.',
  fixedLines: {3: 'void markAttendance();'},
  mode: PuzzleMode.drag,
  removeFromPool: false,
  chips: ['MAX_STUDENTS', 'MAX_NAMES', 'addStudent', 'addName', 'void', 'int'],
  blanks: [
    PuzzleBlank(number: 1, line: 1, before: '#define ', after: ' 40'),
    PuzzleBlank(number: 2, line: 2, before: 'void ', after: '();'),
    PuzzleBlank(number: 3, line: 4, before: '', after: ' viewReport();'),
  ],
  answers: ['MAX_STUDENTS', 'addStudent', 'void'],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code: '#define MAX_STUDENTS 40',
      description:
          'MAX_STUDENTS names the class-size limit, and 40 is Mr. Cruz’s '
          'largest class.',
    ),
    PuzzleExplanation(
      number: 2,
      code: 'void addStudent();',
      description:
          'addStudent is the first job the attendance system must provide.',
    ),
    PuzzleExplanation(
      number: 3,
      code: 'void viewReport();',
      description:
          'viewReport is a function that displays attendance information '
          'without returning a value.',
    ),
  ],
  hint:
      'Use MAX_STUDENTS for the limit, addStudent for the first function, '
      'and void as the return type for viewReport.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 5,
  completedMessage:
      'The attendance header now defines the class limit and all three jobs.',
);
