import 'package:codenect_project/data/l3_t1_puzzle_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('L3-T1 answers produce the complete appointment header', () {
    const answers = ['100', 'age', 'searchAppointment', 'endif'];
    expect(l3T1Puzzle.isCorrect(answers), isTrue);
    expect(
      l3T1Puzzle.isCorrect(['100', 'age', 'searchAppointments', 'endif']),
      isFalse,
    );

    String renderLine(int lineNumber) {
      final blankIndex = l3T1Puzzle.blanks.indexWhere(
        (blank) => blank.line == lineNumber,
      );
      if (blankIndex < 0) return l3T1Puzzle.fixedLines[lineNumber] ?? '';
      final blank = l3T1Puzzle.blanks[blankIndex];
      return '${blank.before}${answers[blankIndex]}${blank.after}';
    }

    expect(
      <String>[
        for (var line = 1; line <= l3T1Puzzle.lineCount; line++)
          renderLine(line),
      ],
      [
        '#ifndef APPOINTMENT_FUNCTIONS_H',
        '#define APPOINTMENT_FUNCTIONS_H',
        '',
        '#define MAX_APPOINTMENTS 100',
        '',
        'struct Appointment {',
        '    int id;',
        '    char patientName[50];',
        '    int age;',
        '    char doctor[50];',
        '    char date[20];',
        '    char time[20];',
        '    char reason[100];',
        '    int active;',
        '};',
        '',
        'void bookAppointment();',
        'void viewAppointments();',
        'void searchAppointment();',
        'void cancelAppointment();',
        '',
        '#endif',
      ],
    );
  });
}
