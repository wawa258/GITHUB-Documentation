import 'l1_t1_puzzle_data.dart';

const l2T3Puzzle = PuzzleData(
  id: 'L2-T3',
  taskNumber: 3,
  title: 'LEVEL 2 TASK 3',
  fileName: 'attendance_functions.c',
  instruction: 'Read the code and predict what it prints.',
  fixedLines: {
    1: '// students: Maria, Juan, Ana',
    2: '// status:   P,    A,   P      studentCount = 3',
    3: '',
    4: 'void viewReport() {',
    5: '    int present = 0;',
    6: '    for (int i = 0; i < studentCount; i++) {',
    7: '        printf("%s - %c\\n", students[i], status[i]);',
    8: "        if (status[i] == 'P')",
    9: '            present++;',
    10: '    }',
    11: '    printf("Present: %d\\n", present);',
    12: '}',
  },
  mode: PuzzleMode.predictOutput,
  removeFromPool: false,
  chips: [],
  blanks: [],
  answers: [],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code: 'Maria - P\nJuan - A\nAna - P\nPresent: 2',
      description:
          'The loop prints all three students. Maria and Ana have status P, '
          'so present is incremented twice and the final total is 2.',
    ),
  ],
  hint:
      'Follow each status in order. Only the students marked P increase the '
      'present counter.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 5,
  completedMessage:
      'viewReport lists all three students and reports two present.',
  choices: [
    PuzzleChoice(
      label: 'A',
      output: 'Maria - P, Juan - A, Ana - P, Present: 2',
    ),
    PuzzleChoice(
      label: 'B',
      output: 'Maria - P, Juan - A, Ana - P, Present: 3',
    ),
    PuzzleChoice(
      label: 'C',
      output: 'Maria - P, Juan - A, Ana - P, Present: 1',
    ),
    PuzzleChoice(label: 'D', output: 'Present: 2'),
  ],
  correctChoice: 'A',
);
