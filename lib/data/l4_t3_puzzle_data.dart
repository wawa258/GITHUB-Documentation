import 'l1_t1_puzzle_data.dart';

const l4T3Puzzle = PuzzleData(
  id: 'L4-T3',
  taskNumber: 3,
  title: 'LEVEL 4 TASK 3',
  fileName: 'grade_functions.c',
  instruction: 'Read the code and predict what it prints.',
  fixedLines: {
    1: '// student 1: Ana, grades 90, 85, 80 -> average = 85',
    2: '// student 2: Ben, grades 70, 75, 80 -> average = 75',
    3: '// studentCount = 2',
    4: '',
    5: 'void viewGrades() {',
    6: '    for (int i = 0; i < studentCount; i++) {',
    7: '        printf("%s: %.2f\\n", students[i].name, students[i].average);',
    8: '    }',
    9: '}',
  },
  mode: PuzzleMode.predictOutput,
  removeFromPool: false,
  chips: [],
  blanks: [],
  answers: [],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code: 'Ana: 85.00\nBen: 75.00',
      description:
          'The loop prints both students on separate lines. The %.2f format '
          'prints exactly two digits after the decimal point, so 85 and 75 '
          'appear as 85.00 and 75.00.',
    ),
  ],
  hint:
      'Follow the loop through both students. The %.2f conversion prints '
      'exactly two digits after the decimal point.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 5,
  completedMessage:
      'viewGrades() prints every student’s average with exactly two decimal '
      'places.',
  choices: [
    PuzzleChoice(label: 'A', output: 'Ana: 85.00\nBen: 75.00'),
    PuzzleChoice(label: 'B', output: 'Ana: 85\nBen: 75'),
    PuzzleChoice(label: 'C', output: 'Ana: 85.0\nBen: 75.0'),
    PuzzleChoice(label: 'D', output: 'Ana: 85.000000\nBen: 75.000000'),
  ],
  correctChoice: 'A',
);
