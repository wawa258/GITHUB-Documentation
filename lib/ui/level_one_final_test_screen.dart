import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'computer_widgets.dart';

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
  final List<_TerminalLine> _terminalLines = [];
  String _activeTab = 'Terminal';
  _ProgramInput _inputMode = _ProgramInput.none;
  bool _hasRun = false;
  bool _hasExited = false;

  @override
  void dispose() {
    _inputController.dispose();
    _terminalScrollController.dispose();
    super.dispose();
  }

  void _append(String text, {bool input = false}) {
    _terminalLines.add(
      _TerminalLine(
        text,
        input ? const Color(0xFFEDE8FA) : ComputerColors.green,
      ),
    );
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

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: true,
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent &&
            event.logicalKey == LogicalKeyboardKey.escape) {
          widget.onExit();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: Material(
        color: const Color(0xFF090611),
        child: SafeArea(
          child: Center(
            child: FittedBox(
              fit: BoxFit.contain,
              child: SizedBox(
                width: 844,
                height: 390,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: SvgPicture.asset(
                        'assets/images/Run Program.svg',
                        fit: BoxFit.fill,
                      ),
                    ),
                    _buildTabs(),
                    Positioned(
                      left: 28,
                      top: 108,
                      width: 788,
                      height: 189,
                      child: _activeTab == 'Terminal'
                          ? _buildTerminalOutput()
                          : _buildCodeView(),
                    ),
                    Positioned(
                      left: 26.5,
                      top: 306.5,
                      width: 691,
                      height: 39,
                      child: _buildInputRow(),
                    ),
                    Positioned(
                      left: 26.5,
                      top: 17.5,
                      width: 35,
                      height: 35,
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: widget.onExit,
                          child: const SizedBox.expand(),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 678,
                      top: 17,
                      width: 140,
                      height: 36,
                      child: Material(
                        key: const ValueKey('final-program-run'),
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: _runProgram,
                          child: const SizedBox.expand(),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 726.5,
                      top: 306.5,
                      width: 91,
                      height: 39,
                      child: Material(
                        key: const ValueKey('final-program-enter'),
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => _submitInput(_inputController.text),
                          child: const SizedBox.expand(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabs() {
    const tabs = <(String, double)>[
      ('main.c', 82),
      ('todo.c', 82),
      ('todo.h', 82),
      ('Terminal', 94),
    ];
    return Positioned(
      left: 28,
      top: 72,
      width: 788,
      height: 36,
      child: Row(
        children: [
          for (final (tab, width) in tabs)
            SizedBox(
              width: width,
              child: InkWell(
                onTap: () => setState(() => _activeTab = tab),
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _activeTab == tab
                        ? ComputerColors.codeBackground
                        : const Color(0xFF1A0B3D),
                    border: Border(
                      bottom: BorderSide(
                        color: _activeTab == tab
                            ? ComputerColors.yellow
                            : const Color(0xFF352259),
                        width: _activeTab == tab ? 2 : 1,
                      ),
                    ),
                  ),
                  child: Text(
                    tab,
                    style: TextStyle(
                      color: _activeTab == tab
                          ? ComputerColors.yellow
                          : ComputerColors.purpleLight,
                      fontSize: 11,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
              ),
            ),
          const Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(color: Color(0xFF1A0B3D)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTerminalOutput() {
    return Container(
      color: ComputerColors.codeBackground,
      padding: const EdgeInsets.fromLTRB(24, 14, 14, 10),
      child: _terminalLines.isEmpty
          ? const Align(
              alignment: Alignment.topLeft,
              child: Text(
                'Click Run program to test the to-do list.',
                style: TextStyle(
                  color: ComputerColors.purpleLight,
                  fontFamily: 'monospace',
                  fontSize: 12,
                ),
              ),
            )
          : ListView.builder(
              controller: _terminalScrollController,
              itemCount: _terminalLines.length,
              itemBuilder: (context, index) {
                final line = _terminalLines[index];
                return Text(
                  line.text,
                  style: TextStyle(
                    color: line.color,
                    fontFamily: 'monospace',
                    fontSize: 12,
                    height: 1.45,
                  ),
                );
              },
            ),
    );
  }

  Widget _buildInputRow() {
    final inputEnabled =
        _activeTab == 'Terminal' &&
        _inputMode != _ProgramInput.none &&
        !_hasExited;
    return Container(
      decoration: BoxDecoration(
        color: ComputerColors.codeBackground,
        border: Border.all(color: const Color(0xFF352259)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          const Text(
            '>',
            style: TextStyle(
              color: ComputerColors.yellow,
              fontFamily: 'monospace',
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              key: const ValueKey('final-program-input'),
              controller: _inputController,
              enabled: inputEnabled,
              onSubmitted: _submitInput,
              style: const TextStyle(
                color: Colors.white,
                fontFamily: 'monospace',
                fontSize: 13,
              ),
              decoration: InputDecoration(
                border: InputBorder.none,
                isDense: true,
                hintText: !_hasRun
                    ? 'Run the program to begin'
                    : _hasExited
                    ? 'Program finished'
                    : switch (_inputMode) {
                        _ProgramInput.choice => 'Type a menu choice (1-4)',
                        _ProgramInput.task => 'Type a task, then press Enter',
                        _ProgramInput.taskNumber => 'Enter a task number',
                        _ProgramInput.none => '',
                      },
                hintStyle: const TextStyle(
                  color: ComputerColors.purpleLight,
                  fontFamily: 'monospace',
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCodeView() {
    final code = _files[_activeTab];
    if (code == null) return const SizedBox.shrink();
    final lines = code.split('\n');
    return Container(
      width: double.infinity,
      color: ComputerColors.codeBackground,
      padding: const EdgeInsets.all(14),
      child: SingleChildScrollView(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              List<String>.generate(
                lines.length,
                (index) => '${index + 1}',
              ).join('\n'),
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: Color(0xFF77718A),
                fontFamily: 'monospace',
                fontSize: 11,
                height: 1.45,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Text(
                  code,
                  style: const TextStyle(
                    color: Color(0xFFE8E3F7),
                    fontFamily: 'monospace',
                    fontSize: 11,
                    height: 1.45,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _ProgramInput { none, choice, task, taskNumber }

class _TerminalLine {
  const _TerminalLine(this.text, this.color);

  final String text;
  final Color color;
}
