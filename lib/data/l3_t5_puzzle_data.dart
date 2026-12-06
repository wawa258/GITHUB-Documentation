import 'l1_t1_puzzle_data.dart';

const l3T5Puzzle = PuzzleData(
  id: 'L3-T5',
  taskNumber: 5,
  title: 'LEVEL 3 TASK 5',
  fileName: 'appointment_functions.c',
  instruction: 'The code below has a bug. Identify and fix it so that it works correctly.',
  fixedLines: {
    1: 'void cancelAppointment() {',
    2: '    int id;',
    3: '    printf("Enter Appointment ID: ");',
    4: '    scanf("%d", &id);',
    5: '    for (int i = 0; i < appointmentCount; i++) {',
    6: '        if (appointments[i].id == id) {',
    7: '            appointments[i].active = 1;',
    8: '            printf("Appointment cancelled.\\n");',
    9: '            return;',
    10: '        }',
    11: '    }',
    12: '    printf("Appointment not found.\\n");',
    13: '}',
  },
  mode: PuzzleMode.findBug,
  removeFromPool: false,
  chips: [],
  blanks: [],
  answers: [],
  explanations: [
    PuzzleExplanation(
      number: 7,
      code: 'appointments[i].active = 0;',
      description:
          'Set active to 0 when cancelling. The viewing and search functions '
          'only show appointments with active == 1, so the cancelled booking '
          'will no longer appear.',
    ),
  ],
  hint:
      'A cancelled appointment should be skipped by the list. What value means '
      '“not active”?',
  reward: 1000,
  wrongAnswerPenalty: 1,
  hintPenalty: 0,
  levelTaskCount: 5,
  completedMessage: 'cancelAppointment() now marks a booking inactive so it is skipped by the list.',
  choices: [
    PuzzleChoice(label: 'A', output: 'appointments[i].active = 0;'),
    PuzzleChoice(label: 'B', output: 'appointments[i].id = 0;'),
    PuzzleChoice(label: 'C', output: 'appointmentCount--;'),
  ],
  correctChoice: 'A',
  bugLine: 7,
);
