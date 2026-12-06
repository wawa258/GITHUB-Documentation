import 'package:codenect_project/data/l3_t4_puzzle_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('L3-T4 answers complete searchAppointment()', () {
    const answers = ['0', 'strstr', '1'];
    expect(l3T4Puzzle.isCorrect(answers), isTrue);
    expect(l3T4Puzzle.isCorrect(['1', 'strcmp', '0']), isFalse);

    String renderLine(int lineNumber) {
      final blankIndex = l3T4Puzzle.blanks.indexWhere(
        (blank) => blank.line == lineNumber,
      );
      if (blankIndex < 0) return l3T4Puzzle.fixedLines[lineNumber] ?? '';
      final blank = l3T4Puzzle.blanks[blankIndex];
      return '${blank.before}${answers[blankIndex]}${blank.after}';
    }

    expect(
      <String>[
        for (var line = 1; line <= l3T4Puzzle.lineCount; line++)
          renderLine(line),
      ],
      [
        'void searchAppointment() {',
        '    char name[50];',
        '    int found = 0;',
        '',
        '    printf("Enter patient name: ");',
        '    fgets(name, sizeof(name), stdin);',
        '    name[strcspn(name, "\\n")] = \'\\0\';',
        '',
        '    for (int i = 0; i < appointmentCount; i++) {',
        '        if (appointments[i].active == 1 &&',
        '            strstr(appointments[i].patientName, name) != NULL) {',
        '            printf("ID %d: %s\\n", appointments[i].id, appointments[i].patientName);',
        '            found = 1;',
        '        }',
        '    }',
        '    if (!found)',
        '        printf("No appointment found.\\n");',
        '}',
      ],
    );
    expect(l3T4Puzzle.chips, containsAll(['strstr', 'strcmp', 'strlen']));
  });
}
