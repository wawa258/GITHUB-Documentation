enum PuzzleMode { click, drag, predictOutput, findBug }

class PuzzleChoice {
  const PuzzleChoice({required this.label, required this.output});

  final String label;
  final String output;
}

class PuzzleBlank {
  const PuzzleBlank({
    required this.number,
    required this.line,
    required this.before,
    required this.after,
  });

  final int number;
  final int line;
  final String before;
  final String after;
}

class PuzzleExplanation {
  const PuzzleExplanation({
    required this.number,
    required this.code,
    required this.description,
  });

  final int number;
  final String code;
  final String description;
}

class PuzzleData {
  const PuzzleData({
    required this.id,
    required this.taskNumber,
    required this.title,
    required this.fileName,
    required this.instruction,
    required this.fixedLines,
    required this.mode,
    required this.removeFromPool,
    required this.chips,
    required this.blanks,
    required this.answers,
    required this.explanations,
    required this.hint,
    required this.reward,
    required this.wrongAnswerPenalty,
    required this.hintPenalty,
    required this.levelTaskCount,
    required this.completedMessage,
    this.choices = const [],
    this.correctChoice,
    this.bugLine,
  });

  final String id;
  final int taskNumber;
  final String title;
  final String fileName;
  final String instruction;
  final Map<int, String> fixedLines;
  final PuzzleMode mode;
  final bool removeFromPool;
  final List<String> chips;
  final List<PuzzleBlank> blanks;
  final List<String> answers;
  final List<PuzzleExplanation> explanations;
  final String hint;
  final int reward;
  final int wrongAnswerPenalty;
  final int hintPenalty;
  final int levelTaskCount;
  final String completedMessage;
  final List<PuzzleChoice> choices;
  final String? correctChoice;
  final int? bugLine;

  bool isCorrectChoice(String? choice) => choice == correctChoice;

  int get lineCount => <int>[
    ...fixedLines.keys,
    ...blanks.map((blank) => blank.line),
  ].reduce((left, right) => left > right ? left : right);

  bool isCorrect(List<String?> values) =>
      values.length == answers.length &&
      List<bool>.generate(
        answers.length,
        (index) => values[index] == answers[index],
      ).every((correct) => correct);
}

const l1T1Puzzle = PuzzleData(
  id: 'L1-T1',
  taskNumber: 1,
  title: 'LEVEL 1 TASK',
  fileName: 'task_functions.h',
  instruction:
      'Try to put the code into the right place of this file. '
      'Fill all three numbered blanks.',
  fixedLines: {2: 'void addTask();'},
  mode: PuzzleMode.drag,
  removeFromPool: false,
  chips: [
    '#define',
    '#include',
    'viewTasks',
    'viewTask',
    'void',
    'int',
    'MAX_TASKS',
    '100',
  ],
  blanks: [
    PuzzleBlank(number: 1, line: 1, before: '', after: ' MAX_TASKS 100'),
    PuzzleBlank(number: 2, line: 3, before: 'void ', after: '();'),
    PuzzleBlank(number: 3, line: 4, before: '', after: ' completeTask();'),
  ],
  answers: ['#define', 'viewTasks', 'void'],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code: '#define MAX_TASKS 100',
      description: '#define creates the capacity constant MAX_TASKS.',
    ),
    PuzzleExplanation(
      number: 2,
      code: 'void viewTasks();',
      description: 'The name must match viewTasks exactly, including the s.',
    ),
    PuzzleExplanation(
      number: 3,
      code: 'void completeTask();',
      description: 'void means this function returns no value.',
    ),
  ],
  hint:
      '#define names a constant, the function name must match the one used '
      'later, and these functions return nothing.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 5,
  completedMessage:
      "Mia's program has its menu board. Next, give her tasks a place to stay.",
);

const l1T2Puzzle = PuzzleData(
  id: 'L1-T2',
  taskNumber: 2,
  title: 'LEVEL 1 TASK 2',
  fileName: 'task_functions.c',
  instruction: 'Fill in the four missing parts of addTask().',
  fixedLines: {
    1: 'void addTask() {',
    3: '        printf("List is full.\\n");',
    4: '        return;',
    5: '    }',
    7: '    printf("Enter task: ");',
    9: '    tasks[taskCount][strcspn(tasks[taskCount], "\\n")] = \'\\0\';',
    12: '    printf("Task added!\\n");',
    13: '}',
  },
  mode: PuzzleMode.click,
  removeFromPool: true,
  chips: ['>=', 'fgets', '0', '++', '<', 'scanf', '1', '--'],
  blanks: [
    PuzzleBlank(
      number: 1,
      line: 2,
      before: '    if (taskCount ',
      after: ' MAX_TASKS) {',
    ),
    PuzzleBlank(
      number: 2,
      line: 8,
      before: '    ',
      after: '(tasks[taskCount], 50, stdin);',
    ),
    PuzzleBlank(
      number: 3,
      line: 10,
      before: '    done[taskCount] = ',
      after: ';',
    ),
    PuzzleBlank(number: 4, line: 11, before: '    taskCount ', after: ';'),
  ],
  answers: ['>=', 'fgets', '0', '++'],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code: '>=',
      description: 'Stop when the list has reached its maximum size.',
    ),
    PuzzleExplanation(
      number: 2,
      code: 'fgets',
      description: 'Read the whole task name, including spaces.',
    ),
    PuzzleExplanation(
      number: 3,
      code: '0',
      description: 'A new task starts as unfinished.',
    ),
    PuzzleExplanation(
      number: 4,
      code: '++',
      description: 'Increase taskCount after saving the task.',
    ),
  ],
  hint: 'Use >=, fgets, 0, and ++ in order.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 5,
  completedMessage:
      "Mia's addTask function is ready. Next, help her view the task list.",
);

const l1T3Puzzle = PuzzleData(
  id: 'L1-T3',
  taskNumber: 3,
  title: 'LEVEL 1 TASK 3',
  fileName: 'tasks.c',
  instruction: 'What does viewTasks() print? Choose one output.',
  fixedLines: {
    1: '// tasks: "Buy notebook", "Do laundry", "Study C"',
    2: '// done:  0, 1, 0      taskCount = 3',
    3: '',
    4: 'void viewTasks() {',
    5: '    for (int i = 0; i < taskCount; i++) {',
    6: '        if (done[i] == 1)',
    7: '            printf("[x] %s\\n", tasks[i]);',
    8: '        else',
    9: '            printf("[ ] %s\\n", tasks[i]);',
    10: '    }',
    11: '}',
  },
  mode: PuzzleMode.predictOutput,
  removeFromPool: true,
  chips: [],
  blanks: [],
  answers: [],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code: '[ ] Buy notebook\n[x] Do laundry\n[ ] Study C',
      description:
          'The loop visits all three tasks. Only done[1] is 1, so only '
          '"Do laundry" gets the [x] mark.',
    ),
  ],
  hint:
      'The loop runs three times. Match each task index to done: 0 means '
      'unfinished, and 1 means finished.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 5,
  completedMessage:
      "Mia's task list is visible, with finished tasks marked clearly.",
  choices: [
    PuzzleChoice(
      label: 'A',
      output: '[ ] Buy notebook\n[x] Do laundry\n[ ] Study C',
    ),
    PuzzleChoice(
      label: 'B',
      output: '[x] Buy notebook\n[ ] Do laundry\n[x] Study C',
    ),
    PuzzleChoice(
      label: 'C',
      output: '[ ] Buy notebook\n[ ] Do laundry\n[ ] Study C',
    ),
    PuzzleChoice(label: 'D', output: '[x] Do laundry'),
  ],
  correctChoice: 'A',
);

const l1T4Puzzle = PuzzleData(
  id: 'L1-T4',
  taskNumber: 4,
  title: 'LEVEL 1 TASK 4',
  fileName: 'tasks.c',
  instruction:
      'Click the buggy line in completeTask() before choosing the correct fix.',
  fixedLines: {
    1: 'void completeTask() {',
    2: '    int n;',
    3: '    printf("Task number: ");',
    4: '    scanf("%d", &n);',
    5: '    done[n] = 1;',
    6: '    printf("Task completed!\\n");',
    7: '}',
  },
  mode: PuzzleMode.findBug,
  removeFromPool: true,
  chips: [],
  blanks: [],
  answers: [],
  explanations: [
    PuzzleExplanation(
      number: 5,
      code: 'done[n - 1] = 1;',
      description:
          'The player enters task numbers starting at 1, but arrays start at '
          'index 0. Subtract 1 so task 2 updates done[1].',
    ),
  ],
  hint:
      'The player counts from 1, but the list counts from 0. Adjust the '
      'number before using it as an array position.',
  reward: 1000,
  wrongAnswerPenalty: 1,
  hintPenalty: 0,
  levelTaskCount: 5,
  completedMessage:
      'Task 2 now updates the right list position. Mia will not mark the '
      'wrong task complete.',
  choices: [
    PuzzleChoice(label: 'A', output: 'done[n - 1] = 1;'),
    PuzzleChoice(label: 'B', output: 'done[n + 1] = 1;'),
    PuzzleChoice(label: 'C', output: 'done[n] = 0;'),
  ],
  correctChoice: 'A',
  bugLine: 5,
);

const l1T5Puzzle = PuzzleData(
  id: 'L1-T5',
  taskNumber: 5,
  title: 'LEVEL 1 TASK 5',
  fileName: 'main.c',
  instruction:
      'Complete main.c by placing the four missing menu and loop values.',
  fixedLines: {
    1: '#include <stdio.h>',
    2: '#include "task_functions.h"',
    4: 'int main() {',
    5: '    int choice;',
    7: '    do {',
    9: '        printf("1. Add Task\\n");',
    10: '        printf("2. View Tasks\\n");',
    11: '        printf("3. Complete Task\\n");',
    12: '        printf("4. Exit\\n");',
    13: '        printf("Choice: ");',
    14: '        scanf("%d", &choice);',
    15: '        getchar();',
    17: '        switch (choice) {',
    18: '            case 1: addTask(); break;',
    19: '            case 2: viewTasks(); break;',
    21: '            case 4: printf("Goodbye!\\n"); break;',
    23: '        }',
    25: '    return 0;',
    26: '}',
  },
  mode: PuzzleMode.drag,
  removeFromPool: true,
  chips: ['TO-DO LIST', '3', 'Invalid choice!', '4'],
  blanks: [
    PuzzleBlank(
      number: 1,
      line: 8,
      before: '        printf("\\n=== ',
      after: ' ===\\n");',
    ),
    PuzzleBlank(
      number: 2,
      line: 20,
      before: '            case ',
      after: ': completeTask(); break;',
    ),
    PuzzleBlank(
      number: 3,
      line: 22,
      before: '            default: printf("',
      after: '\\n");',
    ),
    PuzzleBlank(
      number: 4,
      line: 24,
      before: '    } while (choice != ',
      after: ');',
    ),
  ],
  answers: ['TO-DO LIST', '3', 'Invalid choice!', '4'],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code: '=== TO-DO LIST ===',
      description: 'The title labels the menu shown to Mia.',
    ),
    PuzzleExplanation(
      number: 2,
      code: 'case 3: completeTask(); break;',
      description:
          'Complete Task is menu choice 3, so case 3 calls completeTask().',
    ),
    PuzzleExplanation(
      number: 3,
      code: 'default: printf("Invalid choice!\\n");',
      description:
          'The default branch handles any menu number that is not 1–4.',
    ),
    PuzzleExplanation(
      number: 4,
      code: '} while (choice != 4);',
      description: 'The do-while loop repeats until Mia selects 4 to exit.',
    ),
  ],
  hint:
      'The title goes in the header, Complete Task is choice 3, other '
      'numbers are invalid, and 4 exits the loop.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 5,
  completedMessage: 'main.c now connects all three functions in a menu that repeats until Exit.',
);
