import 'package:codenect_project/data/l3_t2_puzzle_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('L3-T2 answers complete bookAppointment()', () {
    const answers = ['1', 'clearInput', '++'];
    expect(l3T2Puzzle.isCorrect(answers), isTrue);
    expect(l3T2Puzzle.isCorrect(['0', 'clearInputs', '++']), isFalse);

    String renderLine(int lineNumber) {
      final blankIndex = l3T2Puzzle.blanks.indexWhere(
        (blank) => blank.line == lineNumber,
      );
      if (blankIndex < 0) return l3T2Puzzle.fixedLines[lineNumber] ?? '';
      final blank = l3T2Puzzle.blanks[blankIndex];
      return '${blank.before}${answers[blankIndex]}${blank.after}';
    }

    expect(
      <String>[
        for (var line = 1; line <= l3T2Puzzle.lineCount; line++)
          renderLine(line),
      ],
      [
        'void bookAppointment() {',
        '    struct Appointment a;',
        '    a.id = appointmentCount + 1;',
        '    a.active = 1;',
        '',
        '    printf("Patient Name: ");',
        '    fgets(a.patientName, sizeof(a.patientName), stdin);',
        '    a.patientName[strcspn(a.patientName, "\\n")] = \'\\0\';',
        '',
        '    printf("Age: ");',
        '    scanf("%d", &a.age);',
        '    clearInput();',
        '',
        '    appointments[appointmentCount] = a;',
        '    appointmentCount++;',
        '}',
      ],
    );
  });
}
