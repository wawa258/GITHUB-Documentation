import 'dart:math' as math;

import 'l1_t1_puzzle_data.dart';

/// One thing the Helper Bot can explain during a task: an answer option or
/// a piece of code in the task.
class HelperTopic {
  const HelperTopic({
    required this.label,
    required this.title,
    required this.what,
    this.when,
    this.example,
    this.warning,
  });

  /// What the button shows, e.g. `#define` or `A`.
  final String label;

  /// The heading of the explanation, e.g. `#define (a compiler command)`.
  final String title;

  /// What it is / what it does.
  final String what;

  /// When and where it is used.
  final String? when;

  /// A short line of example code.
  final String? example;

  /// Something to watch out for, e.g. a look-alike option.
  final String? warning;
}

/// A group of topics shown under one heading in the Helper Bot.
class HelperSection {
  const HelperSection(this.heading, this.topics);

  final String heading;
  final List<HelperTopic> topics;
}

class _Entry {
  const _Entry(this.title, this.what, this.when, [this.example, this.find]);

  final String title;
  final String what;
  final String when;
  final String? example;

  /// How to spot this in a task's code; the token itself when null.
  final String? find;
}

/// What common pieces of C are and when to use them.
const _glossary = <String, _Entry>{
  '#define': _Entry(
    '#define (a compiler command)',
    'Gives a name to a fixed value, called a constant. The compiler swaps '
        'the name for the value everywhere.',
    'At the top of a file, for values that never change, like a maximum '
        'size or a price.',
    '#define MAX_TASKS 100',
  ),
  '#include': _Entry(
    '#include (a compiler command)',
    'Brings another file into your program, so you can use what it has.',
    'At the top of a file, to use libraries like stdio.h (printf, scanf) or '
        'string.h (strcmp, strlen).',
    '#include <stdio.h>',
  ),
  'ifdef': _Entry(
    '#ifdef (a compiler command)',
    'Starts a block of code that is only used if a name was #defined.',
    'In header files, to switch parts of the code on or off.',
    '#ifdef DEBUG',
  ),
  'endif': _Entry(
    '#endif (a compiler command)',
    'Closes a block started by #ifdef or #if.',
    'At the end of every #ifdef / #if block.',
    '#endif',
  ),
  'int': _Entry(
    'int (a type)',
    'The type for whole numbers, like 0, 7 or 100.',
    'For counts, IDs, menu choices and anything without decimals. A '
        'function that gives back a whole number is declared int.',
    'int taskCount = 0;',
  ),
  'float': _Entry(
    'float (a type)',
    'The type for numbers with decimals, like 2.50 or 85.75.',
    'For prices, averages, bills and other values that need decimals.',
    'float price = 2.50;',
  ),
  'void': _Entry(
    'void (a type)',
    'Means "nothing". A void function does its job but gives no value back.',
    'In front of functions that only print or change things, like a menu '
        'option.',
    'void viewTasks();',
  ),
  'char': _Entry(
    'char (a type)',
    'The type for a single character, like \'P\' or \'A\'.',
    'For one-letter codes and answers, or as an array for text.',
    "char mark = 'P';",
  ),
  'return': _Entry(
    'return (a keyword)',
    'Ends the function right away, and can send a value back to whoever '
        'called it.',
    'When a function is done early, or to give back a result.',
    'return total / 3;',
    r'\breturn\b',
  ),
  'break;': _Entry(
    'break (a keyword)',
    'Jumps out of the loop or switch it is in.',
    'At the end of each case in a switch, or to stop a loop early.',
    'case 1: addTask(); break;',
    r'\bbreak;',
  ),
  'continue': _Entry(
    'continue (a keyword)',
    'Skips the rest of this round of the loop and starts the next round.',
    'Inside a loop, to skip items you do not want to handle.',
    'if (done[i]) continue;',
  ),
  'NULL': _Entry(
    'NULL (a special value)',
    'Means "points to nothing".',
    'With pointers, for example to check if a search found nothing.',
    'if (strstr(name, key) != NULL)',
  ),
  'scanf': _Entry(
    'scanf (a library function)',
    'Reads what the user types and stores it in a variable. The variable '
        'needs an & in front of it.',
    'To read numbers or single words from the keyboard.',
    'scanf("%d", &choice);',
    r'\bscanf\(',
  ),
  'printf': _Entry(
    'printf (a library function)',
    'Prints text on the screen. Codes like %d or %s are replaced by the '
        'values after the text.',
    'Whenever the program shows something to the player.',
    'printf("Total: %d\\n", total);',
    r'\bprintf\(',
  ),
  'fgets': _Entry(
    'fgets (a library function)',
    'Reads a whole line of text, spaces included.',
    'To read names or titles that can have spaces. It keeps the newline, so '
        'it is often followed by strcspn.',
    'fgets(name, 50, stdin);',
  ),
  'strcmp': _Entry(
    'strcmp (a library function)',
    'Compares two strings. It gives 0 when they are exactly the same.',
    'To check if two names or words match exactly.',
    'if (strcmp(a, b) == 0)',
  ),
  'strcspn': _Entry(
    'strcspn (a library function)',
    'Finds the position of the first character from a set, like the '
        'newline.',
    'Right after fgets, to cut off the newline at the end of the text.',
    'name[strcspn(name, "\\n")] = \'\\0\';',
  ),
  'strlen': _Entry(
    'strlen (a library function)',
    'Counts how many characters a string has.',
    'To check if text is empty or too long.',
    'if (strlen(name) == 0)',
  ),
  'strstr': _Entry(
    'strstr (a library function)',
    'Looks for one string inside another. It gives NULL when it is not '
        'found.',
    'For searches where part of a name should match.',
    'if (strstr(name, key) != NULL)',
  ),
  'stdin': _Entry(
    'stdin (a special value)',
    'The keyboard input.',
    'As the last argument of fgets, to read what the player types.',
    'fgets(name, 50, stdin);',
  ),
  'stdout': _Entry(
    'stdout (a special value)',
    'The screen output.',
    'With functions that write, like fprintf(stdout, ...).',
    'fprintf(stdout, "Hi\\n");',
  ),
  'fopen': _Entry(
    'fopen (a library function)',
    'Opens a file. The second text is the mode: "r" to read, "w" to write '
        '(starting fresh), "a" to add to the end.',
    'Before reading or saving data in a file.',
    'FILE *f = fopen("data.txt", "w");',
    r'\bfopen\(',
  ),
  'fprintf': _Entry(
    'fprintf (a library function)',
    'Like printf, but writes into a file instead of the screen. The file '
        'must be opened for writing.',
    'To save data into a file.',
    'fprintf(f, "%s\\n", name);',
    r'\bfprintf\(',
  ),
  'fclose': _Entry(
    'fclose (a library function)',
    'Closes a file when you are done with it, so everything is saved.',
    'After reading or writing a file.',
    'fclose(f);',
    r'\bfclose\(',
  ),
  'for': _Entry(
    'for (a loop)',
    'Repeats code a set number of times, with a counter like i.',
    'To go through every item in an array, from index 0 up to the count.',
    'for (int i = 0; i < taskCount; i++)',
    r'\bfor \(',
  ),
  'while': _Entry(
    'while (a loop)',
    'Repeats code as long as its condition is true.',
    'When you do not know how many times to repeat, like asking again '
        'until the input is valid.',
    'while (choice != 4)',
    r'\bwhile \(',
  ),
  'if': _Entry(
    'if (a condition)',
    'Runs the code under it only when the condition is true. It checks '
        'just once.',
    'To make a decision, like "if the task is done, show [x]".',
    'if (done[i] == 1)',
    r'\bif \(',
  ),
  'else': _Entry(
    'else',
    'Runs when the if condition above it is false.',
    'Right after an if, for the "otherwise" case.',
    'else printf("[ ]");',
    r'\belse\b',
  ),
  '&&': _Entry(
    '&& (and)',
    'True only when both sides are true.',
    'When two things must both be true, like "above 10 and at most 20".',
    'if (u > 10 && u <= 20)',
  ),
  '||': _Entry(
    '|| (or)',
    'True when at least one side is true.',
    'When any one of several things is enough, like "row too small or row '
        'too big".',
    'if (row < 1 || row > ROWS)',
  ),
  '==': _Entry(
    '== (equal to)',
    'Checks if two values are the same. It is two = signs; one = stores a '
        'value instead.',
    'In conditions, like checking a menu choice or a status.',
    'if (choice == 1)',
  ),
  '!=': _Entry(
    '!= (not equal to)',
    'Checks if two values are different.',
    'In conditions, like "keep going while choice is not 4".',
    'while (choice != 4)',
  ),
  '<': _Entry(
    '< (less than)',
    'True when the left value is smaller than the right one.',
    'In loops (i < count) and limit checks.',
    'for (int i = 0; i < count; i++)',
    r'[^<]<[^<=]',
  ),
  '>': _Entry(
    '> (greater than)',
    'True when the left value is bigger than the right one.',
    'To check if something went over a limit.',
    'if (score > highest)',
    r'[^->]>[^>=]',
  ),
  '>=': _Entry(
    '>= (greater than or equal)',
    'True when the left value is bigger than or the same as the right one.',
    'For limits that include the limit itself.',
    'if (count >= MAX_TASKS)',
  ),
  '<=': _Entry(
    '<= (less than or equal)',
    'True when the left value is smaller than or the same as the right one.',
    'For limits that include the limit itself.',
    'if (u <= 20)',
  ),
  '++': _Entry(
    '++ (add one)',
    'Adds 1 to a variable.',
    'For counters, like counting tasks or present students.',
    'taskCount++;',
  ),
  '--': _Entry(
    '-- (subtract one)',
    'Subtracts 1 from a variable.',
    'To count down, or when something is removed.',
    'count--;',
  ),
  '+=': _Entry(
    '+= (add to)',
    'Adds a value to a variable and keeps the result in it.',
    'For running totals.',
    'total += price;',
  ),
  '-=': _Entry(
    '-= (subtract from)',
    'Subtracts a value from a variable and keeps the result in it.',
    'To take an amount away, like stock that was sold.',
    'stock -= sold;',
  ),
  '*': _Entry(
    '* (multiply)',
    'Multiplies two values.',
    'For totals like quantity * price, or nights * rate.',
    'float total = quantity * price;',
    r'\w \* \w',
  ),
  '/': _Entry(
    '/ (divide)',
    'Divides one value by another.',
    'For averages, like total / count.',
    'float average = total / 3;',
    r'\w \/ \w',
  ),
  '%': _Entry(
    '% (remainder)',
    'Gives what is left over after dividing, like 7 % 3 = 1.',
    'To check even/odd numbers or wrap around a count.',
    'if (n % 2 == 0)',
    r'\w %\s\w',
  ),
  '%d': _Entry(
    '%d (format code)',
    'Stands for a whole number (int) in printf or scanf.',
    'When printing or reading counts, IDs or menu choices.',
    'printf("%d tasks", count);',
  ),
  '%f': _Entry(
    '%f (format code)',
    'Stands for a decimal number (float). It prints six decimals unless '
        'you add a size like %.2f.',
    'When printing or reading prices, averages or bills.',
    'printf("%f", price);',
  ),
  '%.2f': _Entry(
    '%.2f (format code)',
    'Prints a decimal number with exactly two digits after the point, like '
        '85.00.',
    'For money and averages.',
    'printf("%.2f", bill);',
    r'%\.2f',
  ),
  '%.0f': _Entry(
    '%.0f (format code)',
    'Prints a decimal number with no digits after the point, like 1000.',
    'When a float should look like a whole number.',
    'printf("%.0f", rate);',
    r'%\.0f',
  ),
  '%s': _Entry(
    '%s (format code)',
    'Stands for a string (text) in printf or scanf.',
    'When printing names, titles or other text.',
    'printf("%s", name);',
  ),
  '%c': _Entry(
    '%c (format code)',
    'Stands for a single character.',
    'When printing or reading one letter, like P or A.',
    'scanf(" %c", &mark);',
  ),
  '\\n': _Entry(
    '\\n (newline)',
    'Moves the text to the next line.',
    'At the end of printf text, so the next output starts on a new line.',
    'printf("Done!\\n");',
    r'\\n',
  ),
  '\\t': _Entry(
    '\\t (tab)',
    'Adds a wide space, but stays on the same line.',
    'To line up columns of text.',
    'printf("Name\\tScore\\n");',
    r'\\t',
  ),
  '[ ]': _Entry(
    '[ ] (array index)',
    'Picks one item from an array by its position. Positions start at 0, '
        'so the first item is [0].',
    'To read or change one item, like done[i] or seats[row][col].',
    'done[0] = 1;',
    r'\w\[',
  ),
  '&': _Entry(
    '& (address of)',
    'Gives the place in memory where a variable lives.',
    'In scanf, so it can store what the user typed into that variable.',
    'scanf("%d", &n);',
    r'&\w',
  ),
};

/// Format letters that go right after %.
const _formatLetters = <String, _Entry>{
  'd': _Entry(
    'd (after %)',
    '%d stands for a whole number (int).',
    'For counts, IDs and menu choices.',
    'scanf("%d", &qty);',
  ),
  'f': _Entry(
    'f (after %)',
    '%f stands for a decimal number (float).',
    'For prices and other values with decimals.',
    'scanf("%f", &price);',
  ),
  's': _Entry(
    's (after %)',
    '%s stands for a string (text).',
    'For names and words.',
    'scanf("%s", name);',
  ),
  'c': _Entry(
    'c (after %)',
    '%c stands for a single character.',
    'For one-letter answers like P or A.',
    'scanf(" %c", &mark);',
  ),
};

/// Notes on each answer option of the choice tasks (predict the output and
/// pick the fix), by puzzle id and choice letter. They say what the option
/// means or does, so the player can judge it.
const helperChoiceNotes = <String, Map<String, String>>{
  'L1-T3': {
    'A': 'Every task is printed. Only tasks whose done value is 1 get [x].',
    'B': 'Tasks whose done value is 0 get [x].',
    'C': 'Every task gets [ ], as if no done value were 1.',
    'D': 'Only finished tasks are printed, as if the else printed nothing.',
  },
  'L1-T4': {
    'A': 'Uses index n - 1: task 1 goes to done[0], task 2 to done[1].',
    'B': 'Uses index n + 1: task 1 goes to done[2].',
    'C': 'Keeps index n, and stores 0 (not done) instead of 1.',
  },
  'L2-T3': {
    'A': 'All three students are printed, and only status \'P\' is counted.',
    'B': 'Every student is counted as present, P or A.',
    'C': 'Only one student is counted as present.',
    'D': 'Only the total is printed, as if the printf in the loop never ran.',
  },
  'L2-T4': {
    'A': 'A while loop: it keeps asking until the letter is P or A.',
    'B': 'Uses || (or): true when the letter is not P, or is not A.',
    'C': 'Uses == with && (and): true only if the letter is P and A at once.',
  },
  'L3-T3': {
    'A': 'Every appointment is printed, active or not.',
    'B': 'Only appointments whose active value is 1 are printed.',
    'C': 'The message for when no active appointment is found.',
    'D': 'Only appointments whose active value is 0 are printed.',
  },
  'L3-T5': {
    'A': 'Sets active to 0, the value the other functions treat as cancelled.',
    'B': "Sets the appointment's ID to 0 and leaves active as it is.",
    'C': 'Lowers appointmentCount by one, so the list looks one shorter.',
  },
  'L4-T3': {
    'A': 'Two digits after the decimal point.',
    'B': 'No decimal point at all.',
    'C': 'One digit after the decimal point.',
    'D': 'Six digits after the decimal point, which plain %f prints.',
  },
  'L4-T4': {
    'A': 'Replaces highest when the current average is bigger.',
    'B': 'Replaces highest only when the averages are exactly equal.',
    'C': 'Replaces highest when the average is at most the lowest one.',
  },
  'L5-T3': {
    'A': 'Every book shows as Available.',
    'B': 'Status 0 shows as Available and status 1 as Borrowed.',
    'C': 'Status 0 shows as Borrowed and status 1 as Available.',
    'D': 'Only the borrowed book is printed.',
  },
  'L5-T5': {
    'A': "Sets the book's status to AVAILABLE.",
    'B': "Sets the book's id to AVAILABLE and leaves its status alone.",
    'C': 'Lowers bookCount by one.',
  },
  'L6-T3': {
    'A': 'Middle rate only for usage above 10 and up to 20.',
    'B': 'Middle rate for usage above 10, or up to 20.',
    'C': 'Middle rate for usage of 10 or more, with no upper limit.',
  },
  'L6-T4': {
    'A': 'Each stored bill, printed with two decimals.',
    'B': 'A different, recalculated bill for Pedro.',
    'C': 'A recalculated bill, printed with one decimal.',
    'D': "Each customer's usage instead of the bill.",
  },
  'L7-T3': {
    'A': 'Total = quantity times price, with two decimals.',
    'B': 'Total = quantity plus price.',
    'C': 'Total = the price alone.',
    'D': 'The numbers without the two decimal places.',
  },
  'L7-T5': {
    'A': 'Alerts when the quantity is below LOW_STOCK.',
    'B': 'Alerts only when the quantity equals LOW_STOCK exactly.',
    'C': 'Compares the price with LOW_STOCK.',
  },
  'L8-T3': {
    'A': 'Room 101 Available, room 102 Occupied, rates with no decimals.',
    'B': 'Both rooms Available.',
    'C': 'Room 101 Occupied and room 102 Available.',
    'D': 'Rates printed with two decimals.',
  },
  'L8-T4': {
    'A': 'Bill = nights times rate.',
    'B': 'Bill = nights minus rate.',
    'C': 'Bill = nights divided by rate.',
  },
  'L9-T3': {
    'A': 'X in the second row, third seat.',
    'B': 'X in the second row, second seat.',
    'C': 'X in the third row, third seat.',
    'D': 'X in the first row, second seat.',
  },
  'L9-T4': {
    'A': 'Rejects rows below 1 or above ROWS, and seats below 1 or above COLS.',
    'B': 'Rejects any row or seat bigger than 1.',
    'C': 'Rejects only the last row or the last seat.',
  },
  'L10-T3': {
    'A': 'Row labels start at 1; X at row 1 seat 2 and row 3 seat 1.',
    'B': 'Row labels start at 1; X at row 1 seat 1 and row 3 seat 2.',
    'C': 'Row labels start at 0.',
    'D': 'The second X is in row 2 instead of row 3.',
  },
  'L10-T5': {
    'A': 'Opens the file with "w", for writing.',
    'B': 'Opens the file with "r", for reading.',
    'C': 'Opens the file with "x" alone.',
  },
};

final _name = RegExp(r'^[A-Za-z_][A-Za-z0-9_]*$');
final _number = RegExp(r'^-?\d+(\.\d+)?$');
final _constant = RegExp(r'^[A-Z][A-Z0-9_]*$');

/// What the Helper Bot offers for [data]. Easy options, like plain numbers
/// or single capital letters, are left out.
List<HelperSection> helperSectionsFor(
  PuzzleData data, {
  bool bugFound = false,
}) {
  switch (data.mode) {
    case PuzzleMode.drag:
    case PuzzleMode.click:
      return [HelperSection('ANSWER OPTIONS', _chipTopics(data))]
          .where((section) => section.topics.isNotEmpty)
          .toList();
    case PuzzleMode.predictOutput:
      return [
        HelperSection('ANSWER OPTIONS', _choiceTopics(data)),
        HelperSection('CODE IN THIS TASK', _codeTopics(data)),
      ].where((section) => section.topics.isNotEmpty).toList();
    case PuzzleMode.findBug:
      return [
        if (bugFound) HelperSection('FIX OPTIONS', _choiceTopics(data)),
        HelperSection('CODE IN THIS TASK', _codeTopics(data)),
      ].where((section) => section.topics.isNotEmpty).toList();
  }
}

/// Whether [chip] is too easy to need explaining, like "1", "0" or "E".
bool isEasyOption(String chip, PuzzleData data) {
  if (_number.hasMatch(chip)) return true;
  if (chip.length == 1 && RegExp('[A-Za-z]').hasMatch(chip)) {
    // Format letters after % (d, f, s, c) are worth explaining.
    return !(_usesFormatLetters(data) && _formatLetters.containsKey(chip));
  }
  return false;
}

/// Whether a blank is inside double quotes, i.e. text the program shows.
bool _hasTextBlank(PuzzleData data) =>
    data.blanks.any((blank) => '"'.allMatches(blank.before).length.isOdd);

bool _hasStructBlank(PuzzleData data) =>
    data.blanks.any((blank) => blank.before.trimRight().endsWith('struct'));

bool _usesFormatLetters(PuzzleData data) =>
    data.blanks.any((blank) => blank.before.endsWith('%'));

List<HelperTopic> _chipTopics(PuzzleData data) {
  final seen = <String>{};
  final topics = <HelperTopic>[];
  for (final chip in data.chips) {
    if (!seen.add(chip) || isEasyOption(chip, data)) continue;
    final topic = _chipTopic(chip, data);
    if (topic != null) topics.add(topic);
  }
  return topics;
}

HelperTopic? _chipTopic(String chip, PuzzleData data) {
  final warning = _lookAlike(chip, data);
  final formatLetter = _usesFormatLetters(data) ? _formatLetters[chip] : null;
  final entry = formatLetter ?? _glossary[chip];
  if (entry != null) {
    return HelperTopic(
      label: chip,
      title: entry.title,
      what: entry.what,
      when: entry.when,
      example: entry.example,
      warning: warning,
    );
  }
  final capitalized = RegExp(r'^[A-Z][a-z]+$').hasMatch(chip);
  if (capitalized && _hasStructBlank(data)) {
    return HelperTopic(
      label: chip,
      title: '$chip (a struct name)',
      what:
          'A struct groups related values, like a name, a row and a price, '
          'into one new type. $chip would be the name of that type.',
      when:
          'Right after the word struct, when the struct is defined and when '
          'variables of that type are made.',
      example: 'struct $chip {\n    char name[50];\n};',
      warning: warning,
    );
  }
  if (!_name.hasMatch(chip) || (capitalized && _hasTextBlank(data))) {
    return HelperTopic(
      label: chip,
      title: '"$chip" (text)',
      what: 'Text that the program shows on the screen.',
      when:
          'Text goes inside double quotes, for example in printf. It should '
          'match the words the task asks for.',
      example: 'printf("$chip\\n");',
      warning: warning,
    );
  }
  final words = _words(chip);
  if (_constant.hasMatch(chip)) {
    return HelperTopic(
      label: chip,
      title: '$chip (a constant)',
      what:
          'A fixed value with a name, made with #define. Its name reads '
          '"$words".',
      when:
          'Use the name instead of typing the value again, so it only needs '
          'changing in one place. Constants are written in capital letters.',
      example: '#define $chip ...',
      warning: warning,
    );
  }
  if (_looksLikeFunction(chip, data)) {
    final action = _actionPhrase(chip);
    return HelperTopic(
      label: chip,
      title: '$chip (a function name)',
      what:
          'The name of a block of code that does one job. '
          '${action == null ? 'Its name reads "$words".' : 'From its name, it $action.'}',
      when:
          'A function is declared at the top, written once, and called by '
          'name. The name must be spelled exactly the same every time.',
      example: '$chip();',
      warning: warning,
    );
  }
  return HelperTopic(
    label: chip,
    title: '$chip (a variable name)',
    what:
        'A name that holds a value the program uses. Its name reads '
        '"$words".',
    when: 'Use it where the line needs that value.',
    example: 'printf("%d", $chip);',
    warning: warning,
  );
}

List<HelperTopic> _choiceTopics(PuzzleData data) {
  final notes = helperChoiceNotes[data.id] ?? const {};
  return [
    for (final choice in data.choices)
      HelperTopic(
        label: choice.label,
        title: 'Option ${choice.label}',
        what:
            notes[choice.label] ??
            'Read this option line by line and compare it with the code.',
        when: data.mode == PuzzleMode.findBug
            ? 'Ask yourself: would this line make the function do its job?'
            : 'Ask yourself: is this what the code really does? Go through '
                  'it one line at a time.',
        example: choice.output,
      ),
  ];
}

List<HelperTopic> _codeTopics(PuzzleData data) {
  final code = data.fixedLines.values.join('\n');
  final topics = <HelperTopic>[];
  for (final MapEntry(key: token, value: entry) in _glossary.entries) {
    final pattern = RegExp(entry.find ?? RegExp.escape(token));
    if (!pattern.hasMatch(code)) continue;
    topics.add(
      HelperTopic(
        label: token,
        title: entry.title,
        what: entry.what,
        when: entry.when,
        example: entry.example,
      ),
    );
  }
  return topics;
}

/// A warning when another option looks almost the same as [chip].
String? _lookAlike(String chip, PuzzleData data) {
  for (final other in data.chips.toSet()) {
    if (other == chip || !_name.hasMatch(other) || !_name.hasMatch(chip)) {
      continue;
    }
    final close =
        other.toLowerCase() == chip.toLowerCase() ||
        (math.min(other.length, chip.length) >= 4 &&
            _editDistance(other, chip) <= 2);
    if (close) {
      return '"$other" is also an option. C treats names that differ by one '
          'letter, or by a capital letter, as completely different names.';
    }
  }
  return null;
}

bool _looksLikeFunction(String chip, PuzzleData data) {
  if (data.blanks.any(
    (blank) =>
        blank.after.trimLeft().startsWith('(') &&
        data.answers[data.blanks.indexOf(blank)] == chip,
  )) {
    return true;
  }
  return _actionPhrase(chip) != null;
}

const _verbs = {
  'view': 'shows',
  'show': 'shows',
  'add': 'adds',
  'save': 'saves',
  'search': 'searches for',
  'reserve': 'reserves',
  'compute': 'works out',
  'cancel': 'cancels',
  'borrow': 'borrows',
  'return': 'returns',
  'mark': 'marks',
  'book': 'books',
  'check': 'checks',
  'clear': 'clears',
  'update': 'updates',
  'complete': 'completes',
};

/// "viewTasks" -> "shows tasks"; null when the name doesn't start with a
/// known action.
String? _actionPhrase(String name) {
  final parts = _splitName(name);
  if (parts.length < 2) return null;
  final verb = _verbs[parts.first.toLowerCase()];
  if (verb == null) return null;
  return '$verb ${parts.skip(1).join(' ').toLowerCase()}';
}

String _words(String name) => _splitName(name).join(' ').toLowerCase();

List<String> _splitName(String name) => name
    .replaceAllMapped(RegExp(r'([a-z0-9])([A-Z])'), (m) => '${m[1]} ${m[2]}')
    .split(RegExp(r'[_\s]+'))
    .where((part) => part.isNotEmpty)
    .toList();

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
