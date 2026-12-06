import 'l1_t1_puzzle_data.dart';

const l3T4Puzzle = PuzzleData(
  id: 'L3-T4',
  taskNumber: 4,
  title: 'LEVEL 3 TASK 4',
  fileName: 'appointment_functions.c',
  instruction: 'Try to put the code into the right place of this file.',
  fixedLines: {
    1: 'void searchAppointment() {',
    2: '    char name[50];',
    4: '',
    5: '    printf("Enter patient name: ");',
    6: '    fgets(name, sizeof(name), stdin);',
    7: '    name[strcspn(name, "\\n")] = \'\\0\';',
    8: '',
    9: '    for (int i = 0; i < appointmentCount; i++) {',
    10: '        if (appointments[i].active == 1 &&',
    12: '            printf("ID %d: %s\\n", appointments[i].id, appointments[i].patientName);',
    14: '        }',
    15: '    }',
    16: '    if (!found)',
    17: '        printf("No appointment found.\\n");',
    18: '}',
  },
  mode: PuzzleMode.drag,
  removeFromPool: false,
  chips: ['0', '1', 'strstr', 'strcmp', 'strlen', 'NULL', '2'],
  blanks: [
    PuzzleBlank(number: 1, line: 3, before: '    int found = ', after: ';'),
    PuzzleBlank(
      number: 2,
      line: 11,
      before: '            ',
      after: '(appointments[i].patientName, name) != NULL) {',
    ),
    PuzzleBlank(
      number: 3,
      line: 13,
      before: '            found = ',
      after: ';',
    ),
  ],
  answers: ['0', 'strstr', '1'],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code: 'int found = 0;',
      description:
          'Start at 0 because no matching appointment has printed yet.',
    ),
    PuzzleExplanation(
      number: 2,
      code: 'strstr(appointments[i].patientName, name)',
      description:
          'strstr returns a non-NULL pointer when the patient name contains '
          'the typed text, so partial-name searches work.',
    ),
    PuzzleExplanation(
      number: 3,
      code: 'found = 1;',
      description:
          'Set found to 1 after printing a matching active appointment. If it '
          'stays 0 for the whole loop, the no-appointment message is printed.',
    ),
  ],
  hint:
      'Initialize found to 0, use strstr to search for the typed text inside '
      'each active patient name, then set found to 1 when a match prints.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 5,
  completedMessage: 'searchAppointment() can now find active appointments from a full or partial name.',
);
