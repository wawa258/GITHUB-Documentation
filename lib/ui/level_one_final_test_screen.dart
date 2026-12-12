import 'package:flutter/material.dart';

import 'final_test_frame.dart';

class LevelOneFinalTestScreen extends StatefulWidget {
  const LevelOneFinalTestScreen({super.key, required this.onExit});

  final VoidCallback onExit;

  @override
  State<LevelOneFinalTestScreen> createState() =>
      _LevelOneFinalTestScreenState();
}

class _LevelOneFinalTestScreenState extends State<LevelOneFinalTestScreen> {
  static const _files = <String, String>{
    'main.c': r'''#include <stdio.h>
#include "task_functions.h"

int main() {
    int choice;

    do {
        printf("\n=== TO-DO LIST ===\n1. Add Task\n2. View Tasks\n3. Complete Task\n4. Exit\n");
        printf("Choice: ");
        scanf("%d", &choice);
        getchar();

        switch (choice) {
            case 1: addTask(); break;
            case 2: viewTasks(); break;
            case 3: completeTask(); break;
            case 4: printf("Goodbye!\n"); break;
            default: printf("Invalid choice!\n");
        }
    } while (choice != 4);

    return 0;
}''',
    'todo.c': r'''#include <stdio.h>
#include <string.h>
#include "task_functions.h"

char tasks[MAX_TASKS][50];
int done[MAX_TASKS];
int taskCount = 0;

void addTask() {
    if (taskCount >= MAX_TASKS) {
        printf("List is full.\n");
        return;
    }

    printf("Enter task: ");
    fgets(tasks[taskCount], 50, stdin);
    tasks[taskCount][strcspn(tasks[taskCount], "\n")] = '\0';

    done[taskCount] = 0;
    taskCount++;
    printf("Task added!\n");
}

void viewTasks() {
    for (int i = 0; i < taskCount; i++) {
        if (done[i] == 1)
            printf("[x] %s\n", tasks[i]);
        else
            printf("[i] %s\n", tasks[i]);
    }
}

void completeTask() {
    int n;
    printf("Task number: ");
    scanf("%d", &n);
    if (n < 1 || n > taskCount) {
        printf("Invalid task number.\n");
        return;
    }
    done[n - 1] = 1;
    printf("Task completed!\n");
}''',
    'todo.h': r'''#ifndef TASK_FUNCTIONS_H
#define TASK_FUNCTIONS_H

#define MAX_TASKS 100

void addTask();
void viewTasks();
void completeTask();

#endif''',
  };

  final TextEditingController _inputController = TextEditingController();
  final ScrollController _terminalScrollController = ScrollController();
  final List<String> _tasks = [];
  final Set<int> _completedTasks = {};
  final List<FinalTestLine> _terminalLines = [];
  String _activeTab = FinalTestFrame.terminalTab;
  _ProgramInput _inputMode = _ProgramInput.none;
  bool _hasRun = false;
  bool _hasExited = false;
  bool _viewedTasks = false;
  bool _testPassed = false;

  @override
  void dispose() {
    _inputController.dispose();
    _terminalScrollController.dispose();
    super.dispose();
  }

  void _append(String text, {bool input = false}) {
    _terminalLines.add(FinalTestLine(text, input: input));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_terminalScrollController.hasClients) {
        _terminalScrollController.jumpTo(
          _terminalScrollController.position.maxScrollExtent,
        );
      }
    });
  }

  void _showMenu() {
    _append('=== TO-DO LIST ===');
    _append('1. Add Task');
    _append('2. View Tasks');
    _append('3. Complete Task');
    _append('4. Exit');
    _append('Choice:');
    _inputMode = _ProgramInput.choice;
  }

  void _runProgram() {
    setState(() {
      _tasks.clear();
      _completedTasks.clear();
      _terminalLines.clear();
      _inputController.clear();
      _hasRun = true;
      _hasExited = false;
      _viewedTasks = false;
      _testPassed = false;
      _append('> run', input: true);
      _showMenu();
    });
  }

  void _submitInput(String value) {
    final input = value.trim();
    if (input.isEmpty || _inputMode == _ProgramInput.none || _hasExited) return;

    setState(() {
      _append('> $input', input: true);
      _inputController.clear();
      switch (_inputMode) {
        case _ProgramInput.choice:
          switch (input) {
            case '1':
              if (_tasks.length >= 100) {
                _append('List is full.');
                _showMenu();
              } else {
                _append('Enter task ${_tasks.length + 1}:');
                _inputMode = _ProgramInput.task;
              }
            case '2':
              if (_tasks.isEmpty) {
                _append('No tasks yet.');
              } else {
                _viewedTasks = true;
                for (var index = 0; index < _tasks.length; index++) {
                  _append(
                    '[${_completedTasks.contains(index) ? 'x' : 'i'}] '
                    '${_tasks[index]}',
                  );
                }
              }
              _showMenu();
            case '3':
              _append('Task number:');
              _inputMode = _ProgramInput.taskNumber;
            case '4':
              _append('Goodbye!');
              _inputMode = _ProgramInput.none;
              _hasExited = true;
              _testPassed =
                  _tasks.length >= 2 &&
                  _viewedTasks &&
                  _completedTasks.isNotEmpty;
              _append(
                _testPassed
                    ? 'Test passed: tasks added, viewed, and completed.'
                    : 'Test incomplete. Run the program and try again.',
              );
            default:
              _append('Invalid choice!');
              _showMenu();
          }
        case _ProgramInput.task:
          _tasks.add(input);
          _append('Task added!');
          _showMenu();
        case _ProgramInput.taskNumber:
          final taskNumber = int.tryParse(input);
          if (taskNumber == null ||
              taskNumber < 1 ||
              taskNumber > _tasks.length) {
            _append('Invalid task number.');
          } else {
            _completedTasks.add(taskNumber - 1);
            _append('Task completed!');
          }
          _showMenu();
        case _ProgramInput.none:
          break;
      }
    });
  }

  static const _exampleTasks = ['Buy chalk', 'Grade papers'];

  FinalTestGuide? get _guide => switch (_inputMode) {
    _ProgramInput.choice when _tasks.length < 2 => FinalTestGuide(
      '1',
      'Choice 1 adds a task. You need two (${_tasks.length} so far).',
    ),
    _ProgramInput.choice when !_viewedTasks => const FinalTestGuide(
      '2',
      'Choice 2 shows your tasks. Check that they are all there.',
    ),
    _ProgramInput.choice when _completedTasks.isEmpty => const FinalTestGuide(
      '3',
      'Choice 3 marks a task as done.',
    ),
    _ProgramInput.choice => const FinalTestGuide(
      '4',
      'Everything works! Choice 4 closes the program and ends the test.',
    ),
    _ProgramInput.task => FinalTestGuide(
      _exampleTasks[_tasks.length % _exampleTasks.length],
      'This is the name of the task. You can also type your own.',
    ),
    _ProgramInput.taskNumber when _tasks.isEmpty => const FinalTestGuide(
      '1',
      'There are no tasks yet, so this only goes back to the menu.',
    ),
    _ProgramInput.taskNumber => const FinalTestGuide(
      '1',
      'The number of the task that is done. 1 is your first task.',
    ),
    _ProgramInput.none => null,
  };

  @override
  Widget build(BuildContext context) {
    final inputEnabled =
        _activeTab == FinalTestFrame.terminalTab &&
        _inputMode != _ProgramInput.none &&
        !_hasExited;
    return FinalTestFrame(
      levelLabel: 'LEVEL 1 · RUN PROGRAM',
      title: 'To-Do List System',
      level: 1,
      onBack: widget.onExit,
      runKey: const ValueKey('final-program-run'),
      onRun: _runProgram,
      files: _files,
      activeTab: _activeTab,
      onTabSelected: (tab) => setState(() => _activeTab = tab),
      lines: _terminalLines,
      emptyMessage: 'Click Run program to test the to-do list.',
      terminalScrollController: _terminalScrollController,
      inputController: _inputController,
      inputKey: const ValueKey('final-program-input'),
      enterKey: const ValueKey('final-program-enter'),
      inputEnabled: inputEnabled,
      inputHint: !_hasRun
          ? 'Run the program to begin'
          : _hasExited
          ? 'Program finished'
          : switch (_inputMode) {
              _ProgramInput.choice => 'Type a menu choice (1-4)',
              _ProgramInput.task => 'Type a task, then press Enter',
              _ProgramInput.taskNumber => 'Enter a task number',
              _ProgramInput.none => '',
            },
      onSubmit: _submitInput,
      hasRun: _hasRun,
      finished: _hasExited,
      checklist: FinalTestChecklist(
        description:
            'Follow the yellow box: it always shows the next step, even after a '
            'mistake.',
        guide: _guide,
        items: [
          ('Add two tasks (choice 1)', _tasks.length >= 2),
          ('View your tasks (choice 2)', _viewedTasks),
          ('Complete a task (choice 3)', _completedTasks.isNotEmpty),
          ('Exit with choice 4', _hasExited && _testPassed),
        ],
        passed: _testPassed,
        continueKey: const ValueKey('final-program-continue'),
        onContinue: widget.onExit,
      ),
    );
  }
}

enum _ProgramInput { none, choice, task, taskNumber }
