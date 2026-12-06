import 'l1_t1_puzzle_data.dart';

const l3T1Puzzle = PuzzleData(
  id: 'L3-T1',
  taskNumber: 1,
  title: 'LEVEL 3 TASK 1',
  fileName: 'appointment_functions.h',
  instruction:
      'Complete the appointment header by filling the four numbered blanks.',
  fixedLines: {
    1: '#ifndef APPOINTMENT_FUNCTIONS_H',
    2: '#define APPOINTMENT_FUNCTIONS_H',
    3: '',
    5: '',
    6: 'struct Appointment {',
    7: '    int id;',
    8: '    char patientName[50];',
    10: '    char doctor[50];',
    11: '    char date[20];',
    12: '    char time[20];',
    13: '    char reason[100];',
    14: '    int active;',
    15: '};',
    16: '',
    17: 'void bookAppointment();',
    18: 'void viewAppointments();',
    20: 'void cancelAppointment();',
    21: '',
  },
  mode: PuzzleMode.drag,
  removeFromPool: false,
  chips: [
    '100',
    '10',
    'age',
    'years',
    'searchAppointment',
    'searchAppointments',
    'endif',
    'ifdef',
  ],
  blanks: [
    PuzzleBlank(
      number: 1,
      line: 4,
      before: '#define MAX_APPOINTMENTS ',
      after: '',
    ),
    PuzzleBlank(number: 2, line: 9, before: '    int ', after: ';'),
    PuzzleBlank(number: 3, line: 19, before: 'void ', after: '();'),
    PuzzleBlank(number: 4, line: 22, before: '#', after: ''),
  ],
  answers: ['100', 'age', 'searchAppointment', 'endif'],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code: '#define MAX_APPOINTMENTS 100',
      description: 'The clinic keeps a maximum of 100 appointments.',
    ),
    PuzzleExplanation(
      number: 2,
      code: 'int age;',
      description: 'Each appointment stores the patient’s age as an integer.',
    ),
    PuzzleExplanation(
      number: 3,
      code: 'void searchAppointment();',
      description: 'The function is named searchAppointment, singular, and returns no value.',
    ),
    PuzzleExplanation(
      number: 4,
      code: '#endif',
      description: 'The final #endif closes the header guard.',
    ),
  ],
  hint:
      'Use the 100-appointment limit, the integer field age, the singular '
      'searchAppointment function, and endif to close the guard.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 5,
  completedMessage: 'The appointment header now groups every patient detail and declares all four clinic functions.',
);
