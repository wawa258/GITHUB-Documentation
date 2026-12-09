import 'dart:math' as math;

import 'l1_t1_puzzle_data.dart';

/// Why a wrong answer is wrong, shown when the player gets a task wrong.
///
/// Fill-in-the-blank tasks get a reason built from what the chosen code
/// does (see [_codeMeanings]) and how it differs from what the line needs,
/// without giving the answer away. Choice tasks (predict the output, pick
/// the fix) use the reasons written for each wrong choice below.

/// Written reasons for wrong choices, by puzzle id and choice letter.
const wrongChoiceReasons = <String, Map<String, String>>{
  // Level 1
  'L1-T3': {
    'B':
        'B flips the marks. done[i] == 1 prints [x], and only done[1] '
        '(Do laundry) is 1.',
    'C':
        'C has no [x] at all, but Do laundry has done = 1, so the if prints '
        '[x] for it.',
    'D':
        'D shows only one task. The loop visits every task, and the else '
        'prints the unfinished ones too.',
  },
  'L1-T4': {
    'B':
        'B moves the wrong way. Task numbers start at 1 and array indexes at '
        '0, so task n is at index n - 1, not n + 1.',
    'C':
        'C writes 0, which means "not done", and still uses done[n], the '
        'wrong spot.',
  },
  // Level 2
  'L2-T3': {
    'B':
        'B counts Juan, but his status is A, so the if skips him. Only Maria '
        'and Ana add to present.',
    'C':
        'C counts only one student, but Maria and Ana are both P, so present '
        'goes up twice.',
    'D':
        'D leaves out the list. The printf inside the loop prints every '
        'student before the total.',
  },
  'L2-T4': {
    'B':
        "B uses ||. Every letter is either not 'P' or not 'A', so this is "
        'always true and would reject P and A too.',
    'C':
        "C can never be true: mark can't be 'P' and 'A' at the same time, so "
        'a wrong letter is never caught.',
  },
  // Level 3
  'L3-T3': {
    'A':
        "A also prints Ben, but Ben's active is 0 (cancelled). Only "
        'appointments with active == 1 are printed.',
    'C':
        'C only appears when nothing is found. Ana and Carla are active, so '
        'found becomes 1 and the message is skipped.',
    'D':
        'D prints only Ben, the cancelled one. The if prints appointments '
        'with active == 1, not 0.',
  },
  'L3-T5': {
    'B':
        'B changes the ID to 0. The appointment stays active, so it would '
        'still be shown.',
    'C':
        'C lowers the count, which hides the last appointment in the list, '
        'not the one being cancelled.',
  },
  // Level 4
  'L4-T3': {
    'B': 'B shows whole numbers, but %.2f always prints two decimal places.',
    'C': 'C has one decimal place. %.2f prints two, like 85.00.',
    'D':
        'D has six decimals. That is what plain %f prints; %.2f limits it '
        'to two.',
  },
  'L4-T4': {
    'B':
        'B only updates when the averages are equal, so a higher average '
        'would never become the highest.',
    'C':
        'C compares with lowest, so highest would be set from low values. '
        'The highest check needs >.',
  },
  // Level 5
  'L5-T3': {
    'A':
        'A shows Pointers as Available, but its status is 1 (BORROWED), so '
        'the else prints Borrowed.',
    'C':
        'C flips every book. Status 0 is AVAILABLE, so books 1 and 3 print '
        'Available.',
    'D': "D shows only one book, but the loop prints every book's line.",
  },
  'L5-T5': {
    'B':
        "B changes the book's ID instead of its status, so the book stays "
        'BORROWED.',
    'C':
        'C removes the last book from the count instead of putting this one '
        'back as AVAILABLE.',
  },
  // Level 6
  'L6-T3': {
    'B':
        'B uses ||, which is true for every usage (any number is over 10 or '
        'at most 20), so everyone would pay the middle rate.',
    'C':
        'C still has no upper limit, so usage like 25 matches it before the '
        'high tier is checked.',
  },
  'L6-T4': {
    'B':
        "B shows 360.00 for Pedro, but the function only prints the stored "
        "bill, 300.0. It doesn't calculate anything.",
    'C':
        'C has the wrong bill for Pedro and only one decimal place. %.2f '
        'prints two, like 300.00.',
    'D': 'D prints the usage, but the printf uses customers[i].bill.',
  },
  // Level 7
  'L7-T3': {
    'B':
        'B adds quantity and price (10 + 5 = 15). The code multiplies them '
        'with *.',
    'C': 'C prints the price as the total. The last value is quantity * price.',
    'D':
        'D drops the decimals. %.2f always prints two decimal places, like '
        '5.00 and 50.00.',
  },
  'L7-T5': {
    'B':
        'B only matches items with exactly LOW_STOCK left, so items with '
        'even fewer are missed.',
    'C': 'C compares the price, but low stock is about the quantity left.',
  },
  // Level 8
  'L8-T3': {
    'B':
        'B shows room 102 as Available, but its occupied is 1, so the else '
        'prints Occupied.',
    'C': 'C swaps the rooms. occupied == 0 means Available, and that is room 101.',
    'D':
        'D shows two decimals, but %.0f prints no decimal places: 1000, not '
        '1000.00.',
  },
  'L8-T4': {
    'B':
        'B subtracts the rate from the nights. A stay costs nights times rate.',
    'C':
        'C divides, which gives a tiny number. Three nights at 1000 should '
        'cost 3000, so multiply.',
  },
  // Level 9
  'L9-T3': {
    'B':
        'B marks the middle seat. seats[1][2] means row index 1 (the second '
        'row) and seat index 2 (the third seat).',
    'C':
        'C marks the third row. Row index 1 is the second row, because '
        'indexes start at 0.',
    'D': 'D marks a seat in the first row, but seats[1][2] is in the second row.',
  },
  'L9-T4': {
    'B':
        'B rejects good seats: row 2 or seat 2 are valid, but row > 1 calls '
        'them invalid. It also has no upper limits.',
    'C':
        'C rejects the last row and seat, which are valid, and still lets '
        'rows above ROWS through.',
  },
  // Level 10
  'L10-T3': {
    'B':
        'B swaps the indexes. In taken[r][c] the first index is the row, so '
        'taken[0][1] is row 1, seat 2.',
    'C': 'C labels the rows 0, 1, 2. The code prints r + 1, so labels start at 1.',
    'D':
        'D puts the second X in row 2. taken[2][0] uses index 2, the third '
        'row, because indexes start at 0.',
  },
  'L10-T5': {
    'B':
        'B is the same as the bug: "r" opens the file only for reading, so '
        'fprintf cannot write the tickets.',
    'C':
        '"x" is not a file mode on its own in C. To write to a file, open it '
        'with "w".',
  },
};

/// What each piece of code does, for the reason shown when it is put in the
/// wrong blank.
const _codeMeanings = <String, String>{
  '#define': 'creates a named constant, like #define MAX 10.',
  '#include':
      "brings another file into the program, like <stdio.h>. It can't name "
      'a constant or a function.',
  'ifdef': 'starts a block that is only used if a name was #defined.',
  'endif': 'closes an #ifdef block.',
  'int': 'is the type for whole numbers, like 3 or 100.',
  'float': 'is the type for numbers with decimals, like 2.50.',
  'void': 'means "nothing": a void function returns no value.',
  'return': 'ends the function, and can send a value back.',
  'break;': 'jumps out of the loop or switch right away.',
  'continue': 'skips the rest of this loop round and starts the next one.',
  'NULL': 'means "points to nothing". It is used with pointers.',
  'scanf': 'reads what the user types.',
  'fgets': 'reads a whole line of text, spaces included.',
  'strcmp': 'compares two strings and gives 0 when they are equal.',
  'strcspn':
      'finds where a character, like the newline, first appears in a '
      'string.',
  'strlen': 'counts the characters in a string.',
  'strstr': 'looks for one string inside another.',
  'stdin': 'is the keyboard input.',
  'stdout': 'is the screen output.',
  '%d': 'is for a whole number (int).',
  '%f': 'is for a decimal number (float).',
  '%s': 'is for a string (text).',
  '\\n': 'is a newline: it moves to the next line.',
  '\\t': 'is a tab: it adds space but stays on the same line.',
  '==': 'checks if two values are equal.',
  '!=': 'checks if two values are different.',
  '<': 'checks if the left value is smaller.',
  '>': 'checks if the left value is bigger.',
  '>=': 'checks if the left value is bigger or equal.',
  '++': 'adds 1 to a variable.',
  '--': 'subtracts 1 from a variable.',
  '+=': 'adds a value to a variable, like total += price.',
  '-=': 'subtracts a value from a variable.',
  '*': 'multiplies two values.',
  '/': 'divides two values.',
  '%': 'gives the remainder after dividing.',
};

final _name = RegExp(r'^[A-Za-z_][A-Za-z0-9_]*$');
final _number = RegExp(r'^-?\d+(\.\d+)?$');
final _constantName = RegExp(r'^[A-Z][A-Z0-9_]*$');

/// The reasons for every wrong blank in a fill-in-the-blank task.
String wrongBlanksReason(
  PuzzleData data,
  List<String?> answers,
  Iterable<int> wrongBlanks,
) {
  final indexes = wrongBlanks.toList()..sort();
  return [
    for (final index in indexes)
      wrongBlankReason(
        data,
        index,
        index < answers.length ? answers[index] : null,
      ),
  ].join('\n\n');
}

/// Why [chosen] doesn't belong in blank [index], shown with the line as the
/// player filled it.
String wrongBlankReason(PuzzleData data, int index, String? chosen) {
  final blank = data.blanks[index];
  final label = 'Blank ${blank.number}';
  if (chosen == null || chosen.isEmpty) return '$label is still empty.';
  final filled = '${blank.before}$chosen${blank.after}'.trim();
  return '$label: $filled\n${_blankReason(data, index, chosen)}';
}

String _blankReason(PuzzleData data, int index, String chosen) {
  final blank = data.blanks[index];
  final expected = data.answers[index];

  for (var other = 0; other < data.answers.length; other++) {
    if (other != index && data.answers[other] == chosen) {
      return '"$chosen" is right, but it belongs in blank '
          '${data.blanks[other].number}, not blank ${blank.number}.';
    }
  }
  if (chosen.toLowerCase() == expected.toLowerCase()) {
    return '"$chosen" has the wrong capital letters. C is case-sensitive: '
        'a and A are different, so names must match exactly.';
  }
  if (_name.hasMatch(chosen) &&
      _name.hasMatch(expected) &&
      math.min(chosen.length, expected.length) >= 4 &&
      _editDistance(chosen, expected) <= 2) {
    return '"$chosen" is almost the right name, but not exactly. In C, one '
        'extra or missing letter makes it a different name.';
  }

  final chosenKind = _kindOf(chosen, blank);
  final expectedKind = _kindOf(expected, blank);
  final meaning = _codeMeanings[chosen];

  // A different kind of code: say what the chosen piece is, and what kind
  // of piece this spot needs (without naming it).
  if (chosenKind != expectedKind) {
    final what = meaning != null
        ? '$chosen $meaning'
        : '"$chosen" is ${chosenKind.description}.';
    return '$what This spot needs ${expectedKind.description}.';
  }

  // The same kind, but not the right one.
  switch (chosenKind) {
    case _Kind.number:
      final chosenDecimal = chosen.contains('.');
      if (chosenDecimal != expected.contains('.')) {
        return chosenDecimal
            ? '$chosen has a decimal point, but this line needs a whole '
                  'number.'
            : '$chosen is a whole number, but this line needs a value with '
                  'decimals.';
      }
      return "$chosen isn't the value this line needs. Check the numbers in "
          'the task.';
    case _Kind.text:
      return '"$chosen" isn\'t the text this line should show. Check the '
          'wording the program uses.';
    case _Kind.letter:
      return "'$chosen' isn't the letter this line needs. Check which letter "
          'the task uses.';
    case _Kind.formatLetter:
      return '%$chosen is the wrong format. %d is for int, %f for float, %c '
          'for one character and %s for text.';
    case _Kind.constant:
      return '"$chosen" is a constant from this program, but not the one this '
          'line uses.';
    case _Kind.function:
      return '"$chosen" is a different function. Check which function this '
          'line is about.';
    case _Kind.variable:
      return '"$chosen" is a name from this program, but not the one this '
          'line needs.';
    default:
      return meaning != null
          ? "$chosen $meaning That isn't the right one for this line."
          : '"$chosen" doesn\'t fit this spot.';
  }
}

/// Kinds of code pieces, to explain what a blank needs without giving the
/// answer.
enum _Kind {
  comparison('a comparison, like a check between two values'),
  math('a math operator'),
  update('an operator that changes a variable'),
  type('a type, like int or float'),
  preprocessor('a # command for the compiler'),
  keyword('a C keyword'),
  library('a library function'),
  special('a special value, like NULL or stdin'),
  escape('an escape code, like \\n'),
  format('a format code, like %d'),
  formatLetter('a format letter that goes after %'),
  number('a number'),
  letter('a single letter in quotes'),
  text('text that the program shows'),
  constant('a constant name (in capital letters)'),
  function('a function name'),
  variable('a variable name');

  const _Kind(this.description);

  final String description;
}

_Kind _kindOf(String token, PuzzleBlank blank) {
  const comparisons = {'==', '!=', '<', '>', '<=', '>='};
  const maths = {'+', '-', '*', '/', '%'};
  const updates = {'++', '--', '+=', '-=', '='};
  const types = {'int', 'float', 'void', 'char', 'double'};
  const preprocessor = {'#define', '#include', 'ifdef', 'endif'};
  const keywords = {'return', 'break;', 'continue'};
  const library = {'scanf', 'fgets', 'strcmp', 'strcspn', 'strlen', 'strstr'};
  const special = {'NULL', 'stdin', 'stdout'};

  final before = blank.before;
  final oneCharacter = token.length == 1;
  if (before.endsWith('%') && oneCharacter) return _Kind.formatLetter;
  if (before.endsWith("'") && oneCharacter) return _Kind.letter;
  if (before.endsWith('"') || blank.after.startsWith('"')) {
    return token.startsWith('%')
        ? _Kind.format
        : token.startsWith('\\')
        ? _Kind.escape
        : _Kind.text;
  }
  if (comparisons.contains(token)) return _Kind.comparison;
  if (maths.contains(token)) return _Kind.math;
  if (updates.contains(token)) return _Kind.update;
  if (types.contains(token)) return _Kind.type;
  if (preprocessor.contains(token)) return _Kind.preprocessor;
  if (keywords.contains(token)) return _Kind.keyword;
  if (library.contains(token)) return _Kind.library;
  if (special.contains(token)) return _Kind.special;
  if (token.startsWith('\\')) return _Kind.escape;
  if (token.startsWith('%')) return _Kind.format;
  if (_number.hasMatch(token)) return _Kind.number;
  if (!_name.hasMatch(token)) return _Kind.text;
  if (_constantName.hasMatch(token) && token.length > 1) {
    return _Kind.constant;
  }
  if (blank.after.trimLeft().startsWith('(')) return _Kind.function;
  return _Kind.variable;
}

/// Why a wrong choice (predicted output or fix) is wrong.
String wrongChoiceReason(PuzzleData data, String? choice) {
  if (choice == null) return 'Pick one of the choices first.';
  final written = wrongChoiceReasons[data.id]?[choice];
  if (written != null) return written;
  return data.mode == PuzzleMode.findBug
      ? "Choice $choice doesn't fix the bug. Think about what the function "
            'should do, then pick the line that does it.'
      : "Choice $choice isn't what this code prints. Go through it one line "
            'at a time and write down what each printf shows.';
}

/// Why a line the player picked in a find-the-bug task is not the bug.
String wrongLineReason(PuzzleData data, int line) {
  final code = (data.fixedLines[line] ?? '').trim();
  if (code.isEmpty || code == '{' || code == '}') {
    return "Line $line only opens or closes a block, so it can't be the bug.";
  }
  return "Line $line isn't the bug. It does what this function needs. Look "
      "for the line whose result doesn't match the task.";
}

int _editDistance(String a, String b) {
  var previous = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final current = List<int>.filled(b.length + 1, 0)..[0] = i;
    for (var j = 1; j <= b.length; j++) {
      final cost = a[i - 1] == b[j - 1] ? 0 : 1;
      current[j] = math.min(
        math.min(current[j - 1] + 1, previous[j] + 1),
        previous[j - 1] + cost,
      );
    }
    previous = current;
  }
  return previous[b.length];
}
