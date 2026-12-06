import 'l1_t1_puzzle_data.dart';

const l3T3Puzzle = PuzzleData(
  id: 'L3-T3',
  taskNumber: 3,
  title: 'LEVEL 3 TASK 3',
  fileName: 'appointment_functions.c',
  instruction: 'Read the code and predict what it prints.',
  fixedLines: {
    1: '// appointments:',
    2: '// ID 1 Ana    active = 1',
    3: '// ID 2 Ben    active = 0 (cancelled)',
    4: '// ID 3 Carla  active = 1       appointmentCount = 3',
    5: '',
    6: 'void viewAppointments() {',
    7: '    int found = 0;',
    8: '    for (int i = 0; i < appointmentCount; i++) {',
    9: '        if (appointments[i].active == 1) {',
    10: '            printf("ID %d: %s\\n", appointments[i].id, appointments[i].patientName);',
    11: '            found = 1;',
    12: '        }',
    13: '    }',
    14: '    if (!found)',
    15: '        printf("No active appointments found.\\n");',
    16: '}',
  },
  mode: PuzzleMode.predictOutput,
  removeFromPool: false,
  chips: [],
  blanks: [],
  answers: [],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code: 'ID 1: Ana\nID 3: Carla',
      description:
          'Ana and Carla have active = 1, so their appointments are printed. '
          'Ben has active = 0 and is skipped. Since two appointments print, '
          'found becomes 1 and the no-active message is not shown.',
    ),
  ],
  hint:
      'Check each active mark in order. Only entries with active == 1 print; '
      'the no-active message appears only if none print.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 5,
  completedMessage: 'viewAppointments() skips cancelled records and lists only active appointments.',
  choices: [
    PuzzleChoice(label: 'A', output: 'ID 1: Ana\nID 2: Ben\nID 3: Carla'),
    PuzzleChoice(label: 'B', output: 'ID 1: Ana\nID 3: Carla'),
    PuzzleChoice(label: 'C', output: 'No active appointments found.'),
    PuzzleChoice(label: 'D', output: 'ID 2: Ben'),
  ],
  correctChoice: 'B',
);
