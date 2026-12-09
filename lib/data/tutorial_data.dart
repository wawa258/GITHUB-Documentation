// lib/data/tutorial_data.dart
//
// The whole C Basics tutorial (source: C_Basics_Tutorial.docx).
// 3 parts, 9 lessons. Each lesson has 4 learning points, an example program,
// its output and a 2-question test.
//
// - Bold text inside `points` is marked with <b>...</b>. Use parseBold().
// - `output` may contain real newlines (multi-line output).
// - `explanation` comes from the answer key. Not shown in the UI yet.
// - Strings use raw literals (r'...') where backslashes must stay literal.

class TestQuestion {
  const TestQuestion({
    required this.text,
    required this.options, // always 3 options (a, b, c)
    required this.correctIndex,
    required this.hint,
    this.explanation = '',
  });

  final String text;
  final List<String> options;
  final int correctIndex;
  final String hint;
  final String explanation;
}

class TutorialLesson {
  const TutorialLesson({
    required this.number,
    required this.title,
    required this.points,
    required this.code,
    required this.output,
    required this.questions,
  });

  final int number;
  final String title; // e.g. "Hello, C!"
  final List<String> points; // 4 points, <b>bold</b> markers allowed
  final String code;
  final String output;
  final List<TestQuestion> questions; // 2 questions

  /// Heading used on the lesson screen, e.g. "LESSON 1: HELLO, C!"
  String get heading => 'LESSON $number: ${title.toUpperCase()}';
}

class TutorialPart {
  const TutorialPart({
    required this.label, // "PART 1"
    required this.name, // "Orchard & Pond"
    required this.lessons,
  });

  final String label;
  final String name;
  final List<TutorialLesson> lessons;
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

class TextSegment {
  const TextSegment(this.text, this.bold);
  final String text;
  final bool bold;
}

/// Splits "Every C program starts at <b>main()</b>." into segments.
List<TextSegment> parseBold(String s) {
  final out = <TextSegment>[];
  final re = RegExp(r'<b>(.*?)</b>');
  var last = 0;
  for (final m in re.allMatches(s)) {
    if (m.start > last) out.add(TextSegment(s.substring(last, m.start), false));
    out.add(TextSegment(m.group(1)!, true));
    last = m.end;
  }
  if (last < s.length) out.add(TextSegment(s.substring(last), false));
  return out;
}

/// All lessons in order (1..9).
List<TutorialLesson> get allLessons => [
  for (final p in tutorialParts) ...p.lessons,
];

TutorialLesson? lessonByNumber(int n) {
  for (final l in allLessons) {
    if (l.number == n) return l;
  }
  return null;
}

/// e.g. "PART 1: ORCHARD & POND" for the small label above the lesson title.
String partLabelFor(int lessonNumber) {
  for (final p in tutorialParts) {
    if (p.lessons.any((l) => l.number == lessonNumber)) {
      return '${p.label}: ${p.name}'.toUpperCase();
    }
  }
  return '';
}

// ---------------------------------------------------------------------------
// The tutorial
// ---------------------------------------------------------------------------

const List<TutorialPart> tutorialParts = [
  // ===================== PART 1: Orchard & Pond =====================
  TutorialPart(
    label: 'PART 1',
    name: 'Orchard & Pond',
    lessons: [
      // ---- Lesson 1 ----
      TutorialLesson(
        number: 1,
        title: 'Hello, C!',
        points: [
          'Every C program starts running at <b>main()</b>.',
          '<b>#include</b> pulls in a library.',
          '<b>printf</b> prints text to the screen.',
          'Statements end with a semicolon.',
        ],
        code: r'''#include <stdio.h>

int main(void) {
    printf("Hello, World!\n");
    return 0;
}''',
        output: 'Hello, World!',
        questions: [
          TestQuestion(
            text: 'Where does every C program start running?',
            options: ['main()', 'start()', 'begin()'],
            correctIndex: 0,
            hint: 'Think about where a program begins.',
            explanation: 'Execution always begins at main().',
          ),
          TestQuestion(
            text: r'What does \n do inside a printf string?',
            options: [
              'Starts a new line',
              'Ends the program',
              'Prints the letter n',
            ],
            correctIndex: 0,
            hint: 'Think about what a line break does in text.',
            explanation: r'\n is the newline character.',
          ),
        ],
      ),

      // ---- Lesson 2 ----
      TutorialLesson(
        number: 2,
        title: 'Variables & Types',
        points: [
          'A <b>variable</b> stores a value and needs a type.',
          '<b>int</b> is for whole numbers.',
          '<b>float</b> or <b>double</b> are for decimals.',
          '<b>char</b> is for one character.',
        ],
        code: r'''#include <stdio.h>

int main(void) {
    int age = 12;
    float price = 9.5f;
    char grade = 'A';
    printf("%d %.1f %c\n", age, price, grade);
    return 0;
}''',
        output: '12 9.5 A',
        questions: [
          TestQuestion(
            text: 'Which type stores a single character?',
            options: ['int', 'char', 'float'],
            correctIndex: 1,
            hint: "Think of a single letter like 'A'.",
            explanation: "char holds one character such as 'A'.",
          ),
          TestQuestion(
            text: 'Which line declares an integer named score set to 10?',
            options: [
              'score int = 10;',
              'integer score = 10;',
              'int score = 10;',
            ],
            correctIndex: 2,
            hint: 'The type comes first, then the name.',
            explanation: 'The type comes first: int score = 10;',
          ),
        ],
      ),

      // ---- Lesson 3 ----
      TutorialLesson(
        number: 3,
        title: 'Input & Output',
        points: [
          '<b>printf</b> prints values using format specifiers.',
          '<b>%d</b> int, <b>%f</b> float, <b>%c</b> char, <b>%s</b> text.',
          '<b>scanf</b> reads input from the keyboard.',
          'scanf needs <b>&</b> before the variable name.',
        ],
        // The user is assumed to type 7 when the program runs.
        code: r'''#include <stdio.h>

int main(void) {
    int n;
    printf("Enter a number: ");
    scanf("%d", &n);
    printf("You typed %d\n", n);
    return 0;
}''',
        output: 'Enter a number: 7\nYou typed 7',
        questions: [
          TestQuestion(
            text: 'Which specifier prints an int?',
            options: ['%s', '%d', '%c'],
            correctIndex: 1,
            hint: 'The d stands for decimal integer.',
            explanation: '%d is for int.',
          ),
          TestQuestion(
            text: 'Why does scanf use &n instead of n?',
            options: [
              'It gives scanf the address so it can store the value',
              'It makes n a float',
              'It is optional',
            ],
            correctIndex: 0,
            hint: 'scanf has to know where to write the value.',
            explanation: 'scanf must know where in memory to write.',
          ),
        ],
      ),
    ],
  ),

  // ===================== PART 2: Hamlet Lane =====================
  TutorialPart(
    label: 'PART 2',
    name: 'Hamlet Lane',
    lessons: [
      // ---- Lesson 4 ----
      TutorialLesson(
        number: 4,
        title: 'Operators',
        points: [
          '<b>Arithmetic:</b> + - * / %',
          '<b>Comparison:</b> == != < > <= >=',
          '<b>Logic:</b> && (and), || (or), ! (not)',
          'With two ints, <b>/</b> drops the decimals.',
        ],
        code: r'''#include <stdio.h>

int main(void) {
    int a = 7, b = 2;
    printf("%d %d\n", a / b, a % b);
    printf("%d\n", a > b && b > 0);
    return 0;
}''',
        output: '3 1\n1',
        questions: [
          TestQuestion(
            text: 'What does 7 / 2 give when both are int?',
            options: ['3.5', '3', '4'],
            correctIndex: 1,
            hint: 'Both numbers are whole, so no decimals survive.',
            explanation: 'Integer division drops the decimal part.',
          ),
          TestQuestion(
            text: 'Which operator gives the remainder?',
            options: ['%', '/', '&&'],
            correctIndex: 0,
            hint: 'It is what is left over after dividing.',
            explanation: '7 % 2 is 1.',
          ),
        ],
      ),

      // ---- Lesson 5 ----
      TutorialLesson(
        number: 5,
        title: 'Conditions',
        points: [
          '<b>if</b>, <b>else if</b> and <b>else</b> choose which code runs.',
          'Use <b>==</b> to compare values.',
          'A single <b>=</b> assigns a value.',
          '<b>switch</b> picks between many fixed values.',
        ],
        code: r'''#include <stdio.h>

int main(void) {
    int score = 85;
    if (score >= 90) printf("A\n");
    else if (score >= 80) printf("B\n");
    else printf("Keep going\n");
    return 0;
}''',
        output: 'B',
        questions: [
          TestQuestion(
            text: 'Which operator checks if two values are equal?',
            options: ['=', '==', '=>'],
            correctIndex: 1,
            hint: 'One symbol assigns, two compare.',
            explanation: '= assigns, == compares.',
          ),
          TestQuestion(
            text: 'What does && mean?',
            options: ['OR', 'AND', 'NOT'],
            correctIndex: 1,
            hint: 'It joins two conditions.',
            explanation: '&& is true only when both sides are true.',
          ),
        ],
      ),

      // ---- Lesson 6 ----
      TutorialLesson(
        number: 6,
        title: 'Loops',
        points: [
          '<b>for</b> repeats a set number of times.',
          '<b>while</b> repeats as long as a condition is true.',
          '<b>do-while</b> always runs at least once.',
          '<b>i++</b> adds 1, <b>n--</b> subtracts 1.',
        ],
        code: r'''#include <stdio.h>

int main(void) {
    for (int i = 1; i <= 3; i++) {
        printf("%d ", i);
    }
    int n = 3;
    while (n > 0) {
        printf("%d ", n--);
    }
    return 0;
}''',
        output: '1 2 3 3 2 1',
        questions: [
          TestQuestion(
            text: 'How many times does for (i = 0; i < 5; i++) run?',
            options: ['4', '5', '6'],
            correctIndex: 1,
            hint: 'Count the values i takes, starting from 0.',
            explanation: 'i takes 0, 1, 2, 3, 4: five times.',
          ),
          TestQuestion(
            text: 'Which loop always runs at least once?',
            options: ['do-while', 'while', 'for'],
            correctIndex: 0,
            hint: 'One loop checks its condition at the end.',
            explanation: 'do-while checks its condition after the body.',
          ),
        ],
      ),
    ],
  ),

  // ===================== PART 3: Fields & Riverbend =====================
  TutorialPart(
    label: 'PART 3',
    name: 'Fields & Riverbend',
    lessons: [
      // ---- Lesson 7 ----
      TutorialLesson(
        number: 7,
        title: 'Arrays & Strings',
        points: [
          'An <b>array</b> holds several values of one type.',
          'Indexes start at <b>0</b>.',
          'A <b>string</b> is a char array.',
          r"It ends with the hidden character <b>'\0'</b>.",
        ],
        code: r'''#include <stdio.h>

int main(void) {
    int nums[3] = {10, 20, 30};
    char name[] = "Ana";
    printf("%d %s\n", nums[0], name);
    return 0;
}''',
        output: '10 Ana',
        questions: [
          TestQuestion(
            text: 'What is the index of the first element?',
            options: ['1', '0', '-1'],
            correctIndex: 1,
            hint: 'Counting starts at zero in C.',
            explanation: 'C arrays start at index 0.',
          ),
          TestQuestion(
            text: 'Which character ends a C string?',
            options: [r"'\n'", r"'\0'", "' '"],
            correctIndex: 1,
            hint: 'It is the hidden character at the very end.',
            explanation: r"The null character '\0' marks the end.",
          ),
        ],
      ),

      // ---- Lesson 8 ----
      TutorialLesson(
        number: 8,
        title: 'Functions',
        points: [
          'A <b>function</b> packages code you can reuse.',
          'It has a return type, a name, parameters and a body.',
          '<b>return</b> sends a value back.',
          '<b>void</b> means nothing is returned.',
        ],
        code: r'''#include <stdio.h>

int add(int a, int b) {
    return a + b;
}

int main(void) {
    printf("%d\n", add(2, 3));
    return 0;
}''',
        output: '5',
        questions: [
          TestQuestion(
            text: 'What does return do?',
            options: [
              'Repeats the function',
              'Sends a value back to the caller',
              'Prints the value',
            ],
            correctIndex: 1,
            hint: 'The result goes back to where the function was called.',
            explanation: 'return hands a result back.',
          ),
          TestQuestion(
            text: 'What does a void function return?',
            options: ['0', 'Nothing', 'A string'],
            correctIndex: 1,
            hint: 'Think about what the word void means.',
            explanation: 'void means no value is returned.',
          ),
        ],
      ),

      // ---- Lesson 9 ----
      TutorialLesson(
        number: 9,
        title: 'Pointers',
        points: [
          'A <b>pointer</b> stores the memory address of another variable.',
          '<b>&</b> gets an address.',
          '<b>*</b> follows a pointer to the value it points at.',
          'Changing <b>*p</b> changes the variable it points at.',
        ],
        code: r'''#include <stdio.h>

int main(void) {
    int x = 5;
    int *p = &x;
    *p = 9;
    printf("%d\n", x);
    return 0;
}''',
        output: '9',
        questions: [
          TestQuestion(
            text: 'What does the & operator give you?',
            options: [
              'The address of a variable',
              'The value squared',
              'A copy of a string',
            ],
            correctIndex: 0,
            hint: 'Think of a house address, not the house.',
            explanation: '&x is the address of x.',
          ),
          TestQuestion(
            text: 'After *p = 9; in the example, what is x?',
            options: ['5', '9', 'An address'],
            correctIndex: 1,
            hint: 'p points at x, so *p is x.',
            explanation: 'p points at x, so changing *p changes x.',
          ),
        ],
      ),
    ],
  ),
];
