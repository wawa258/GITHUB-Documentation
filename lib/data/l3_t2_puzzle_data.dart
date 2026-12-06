import 'l1_t1_puzzle_data.dart';

const l3T2Puzzle = PuzzleData(
  id: 'L3-T2',
  taskNumber: 2,
  title: 'LEVEL 3 TASK 2',
  fileName: 'appointment_functions.c',
  instruction:
      'Complete bookAppointment() by filling the three numbered blanks.',
  fixedLines: {
    1: 'void bookAppointment() {',
    2: '    struct Appointment a;',
    3: '    a.id = appointmentCount + 1;',
    5: '',
    6: '    printf("Patient Name: ");',
    7: '    fgets(a.patientName, sizeof(a.patientName), stdin);',
    8: '    a.patientName[strcspn(a.patientName, "\\n")] = \'\\0\';',
    9: '',
    10: '    printf("Age: ");',
    11: '    scanf("%d", &a.age);',
    13: '',
    14: '    appointments[appointmentCount] = a;',
    16: '}',
  },
  mode: PuzzleMode.drag,
  removeFromPool: false,
  chips: ['1', '0', 'clearInput', 'clearInputs', '++', '--', 'scanf'],
  blanks: [
    PuzzleBlank(number: 1, line: 4, before: '    a.active = ', after: ';'),
    PuzzleBlank(number: 2, line: 12, before: '    ', after: '();'),
    PuzzleBlank(
      number: 3,
      line: 15,
      before: '    appointmentCount',
      after: ';',
    ),
  ],
  answers: ['1', 'clearInput', '++'],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code: 'a.active = 1;',
      description: 'A new appointment should be active so it can be viewed.',
    ),
    PuzzleExplanation(
      number: 2,
      code: 'clearInput();',
      description:
          'scanf leaves the Enter key in the input buffer. clearInput removes '
          'it so the next fgets can read the patient’s next text field.',
    ),
    PuzzleExplanation(
      number: 3,
      code: 'appointmentCount++;',
      description: 'Increase the count after saving the appointment in the current slot.',
    ),
  ],
  hint:
      'Start new records as active, clear scanf’s leftover Enter, then '
      'increment appointmentCount after the record is saved.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 5,
  completedMessage: 'bookAppointment() now creates an active record, reads the patient details, and advances the appointment count.',
);
