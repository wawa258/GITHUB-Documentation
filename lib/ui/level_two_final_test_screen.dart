import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'computer_widgets.dart';

class LevelTwoFinalTestScreen extends StatefulWidget {
  const LevelTwoFinalTestScreen({
    super.key,
    required this.onExit,
    required this.onComplete,
  });

  final VoidCallback onExit;
  final VoidCallback onComplete;

  @override
  State<LevelTwoFinalTestScreen> createState() =>
      _LevelTwoFinalTestScreenState();
}

class _LevelTwoFinalTestScreenState extends State<LevelTwoFinalTestScreen> {
  static const _files = <String, String>{
    'main.c': r'''#include <stdio.h>
#include "attendance_functions.h"

int main() {
    int choice;
    do {
        printf("\n1. Add Student\n2. Mark Attendance\n3. View Report\n4. Exit\n");
        printf("Choice: ");
        scanf("%d", &choice);
        getchar();
        switch (choice) {
            case 1: addStudent(); break;
            case 2: markAttendance(); break;
            case 3: viewReport(); break;
            case 4: printf("Goodbye!\n"); break;
            default: printf("Invalid choice!\n");
        }
    } while (choice != 4);
    return 0;
}''',
    'attendance_functions.c': r'''#include <stdio.h>
#include <string.h>
#include <ctype.h>
#include "attendance_functions.h"

char students[MAX_STUDENTS][50];
char attendance[MAX_STUDENTS];
int studentCount = 0;

void addStudent() {
    if (studentCount >= MAX_STUDENTS) return;
    printf("Student name: ");
    fgets(students[studentCount], 50, stdin);
    students[studentCount][strcspn(students[studentCount], "\n")] = '\0';
    attendance[studentCount] = 'A';
    studentCount++;
}

void markAttendance() {
    for (int i = 0; i < studentCount; i++) {
        char status;
        printf("%s (P/A): ", students[i]);
        do {
            scanf(" %c", &status);
            status = (char)toupper(status);
            if (status != 'P' && status != 'A')
                printf("Invalid letter. Please type P or A: ");
        } while (status != 'P' && status != 'A');
        attendance[i] = status;
    }
}

void viewReport() {
    int present = 0;
    for (int i = 0; i < studentCount; i++) {
        printf("%s - %c\n", students[i], attendance[i]);
        if (attendance[i] == 'P') present++;
    }
    printf("Present: %d\n", present);
}''',
    'attendance_functions.h': r'''#ifndef ATTENDANCE_FUNCTIONS_H
#define ATTENDANCE_FUNCTIONS_H

#define MAX_STUDENTS 40

void addStudent();
void markAttendance();
void viewReport();

#endif''',
  };

  final TextEditingController _inputController = TextEditingController();
  final ScrollController _terminalScrollController = ScrollController();
  final List<String> _students = [];
  final List<String> _attendance = [];
  final List<_TerminalLine> _terminalLines = [];
  String _activeTab = 'Terminal';
  _ProgramInput _inputMode = _ProgramInput.none;
  int _studentToMark = 0;
  bool _hasRun = false;
  bool _hasExited = false;
  bool _hasRejectedX = false;
  bool _usedAddStudent = false;
  bool _usedMarkAttendance = false;
  bool _viewedReport = false;
  bool _reportShowsTwoPresent = false;
  bool _testPassed = false;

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
    _append('=== STUDENT ATTENDANCE ===');
    _append('1. Add Student');
    _append('2. Mark Attendance');
    _append('3. View Report');
    _append('4. Exit');
    _append('Choice:');
    _inputMode = _ProgramInput.choice;
  }

  void _runProgram() {
    setState(() {
      _students.clear();
      _attendance.clear();
      _terminalLines.clear();
      _inputController.clear();
      _studentToMark = 0;
      _hasRun = true;
      _hasExited = false;
      _hasRejectedX = false;
      _usedAddStudent = false;
      _usedMarkAttendance = false;
      _viewedReport = false;
      _reportShowsTwoPresent = false;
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
              _usedAddStudent = true;
              if (_students.length >= 40) {
                _append('Class list is full.');
                _showMenu();
              } else {
                _append('Student name:');
                _inputMode = _ProgramInput.studentName;
              }
            case '2':
              if (_students.isEmpty) {
                _append('Add students before marking attendance.');
                _showMenu();
              } else {
                _usedMarkAttendance = true;
                _reportShowsTwoPresent = false;
                _studentToMark = 0;
                _promptForAttendance();
              }
            case '3':
              _viewedReport = true;
              if (_students.isEmpty) {
                _reportShowsTwoPresent = false;
                _append('No students yet.');
              } else {
                var present = 0;
                for (var index = 0; index < _students.length; index++) {
                  final status = _attendance[index];
                  _append('${_students[index]} - $status');
                  if (status == 'P') present++;
                }
                _append('Present: $present');
                _reportShowsTwoPresent = present == 2;
              }
              _showMenu();
            case '4':
              _append('Goodbye!');
              _inputMode = _ProgramInput.none;
              _hasExited = true;
              _testPassed =
                  _students.length == 3 &&
                  _attendance.length == 3 &&
                  _attendance.where((status) => status == 'P').length == 2 &&
                  _hasRejectedX &&
                  _usedAddStudent &&
                  _usedMarkAttendance &&
                  _viewedReport &&
                  _reportShowsTwoPresent;
              _append(
                _testPassed
                    ? 'Test passed: three students, X rejected, Present: 2.'
                    : 'Test incomplete. Run the program and try again.',
              );
            default:
              _append('Invalid choice!');
              _showMenu();
          }
        case _ProgramInput.studentName:
          if (input.isEmpty) {
            _append('Enter a student name.');
            _append('Student name:');
          } else {
            _students.add(input);
            _attendance.add('A');
            _append('Student added!');
            _showMenu();
          }
        case _ProgramInput.attendance:
          final status = input.toUpperCase();
          if (status != 'P' && status != 'A') {
            if (status == 'X') _hasRejectedX = true;
            _append('Invalid letter. Please type P or A:');
          } else {
            _attendance[_studentToMark] = status;
            _studentToMark++;
            if (_studentToMark < _students.length) {
              _promptForAttendance();
            } else {
              _append('Attendance marked!');
              _showMenu();
            }
          }
        case _ProgramInput.none:
          break;
      }
    });
  }

  void _promptForAttendance() {
    _append('${_students[_studentToMark]} (P/A):');
    _inputMode = _ProgramInput.attendance;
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
                height: 450,
                child: CustomPaint(
                  painter: const ComputerGridPainter(),
                  child: Container(
                    margin: const EdgeInsets.all(8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: ComputerColors.purpleBorder,
                        width: 2,
                      ),
                      color: ComputerColors.purpleBackground.withValues(
                        alpha: 0.94,
                      ),
                    ),
                    child: Column(
                      children: [
                        ComputerHeader(
                          rightLabel: 'LEVEL 2 · FINAL TEST',
                          onBack: widget.onExit,
                        ),
                        const SizedBox(height: 10),
                        Expanded(
                          child: Row(
                            children: [
                              Expanded(flex: 2, child: _buildProgramPanel()),
                              const SizedBox(width: 12),
                              SizedBox(width: 250, child: _buildChecklist()),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProgramPanel() {
    return Column(
      children: [
        _buildTabs(),
        Expanded(
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: ComputerColors.codeBackground,
              border: Border.all(color: const Color(0xFF352259)),
            ),
            padding: const EdgeInsets.all(10),
            child: _activeTab == 'Terminal'
                ? _buildTerminalOutput()
                : _buildCodeView(),
          ),
        ),
        const SizedBox(height: 6),
        _buildInputRow(),
      ],
    );
  }

  Widget _buildTabs() {
    return SizedBox(
      height: 30,
      child: Row(
        children: [
          for (final tab in [..._files.keys, 'Terminal'])
            Expanded(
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
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      tab,
                      style: TextStyle(
                        color: _activeTab == tab
                            ? ComputerColors.yellow
                            : ComputerColors.purpleLight,
                        fontSize: 10,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTerminalOutput() {
    if (_terminalLines.isEmpty) {
      return const Align(
        alignment: Alignment.topLeft,
        child: Text(
          'Run the attendance program to begin the test.',
          style: TextStyle(
            color: ComputerColors.purpleLight,
            fontFamily: 'monospace',
            fontSize: 11,
          ),
        ),
      );
    }
    return ListView.builder(
      controller: _terminalScrollController,
      itemCount: _terminalLines.length,
      itemBuilder: (context, index) {
        final line = _terminalLines[index];
        return Text(
          line.text,
          style: TextStyle(
            color: line.color,
            fontFamily: 'monospace',
            fontSize: 11,
            height: 1.35,
          ),
        );
      },
    );
  }

  Widget _buildCodeView() => SingleChildScrollView(
    child: SelectableText(
      _files[_activeTab] ?? '',
      style: const TextStyle(
        color: Color(0xFFEDE8FA),
        fontFamily: 'monospace',
        fontSize: 10,
        height: 1.35,
      ),
    ),
  );

  Widget _buildInputRow() {
    final inputEnabled =
        _activeTab == 'Terminal' &&
        _inputMode != _ProgramInput.none &&
        !_hasExited;
    return SizedBox(
      height: 38,
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: ComputerColors.codeBackground,
                border: Border.all(color: const Color(0xFF352259)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: TextField(
                key: const ValueKey('attendance-final-test-input'),
                controller: _inputController,
                enabled: inputEnabled,
                onSubmitted: _submitInput,
                style: const TextStyle(
                  color: Colors.white,
                  fontFamily: 'monospace',
                  fontSize: 12,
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
                          _ProgramInput.studentName => 'Type a student name',
                          _ProgramInput.attendance =>
                            'Type P or A (try X once)',
                          _ProgramInput.none => '',
                        },
                  hintStyle: const TextStyle(
                    color: ComputerColors.purpleLight,
                    fontFamily: 'monospace',
                    fontSize: 11,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          _actionButton(
            key: const ValueKey('attendance-final-test-enter'),
            label: 'ENTER',
            onPressed: inputEnabled
                ? () => _submitInput(_inputController.text)
                : null,
          ),
        ],
      ),
    );
  }

  Widget _buildChecklist() {
    final checks = <(String, bool)>[
      ('Add three students (choice 1)', _students.length == 3),
      (
        'Mark all three (choice 2)',
        _usedMarkAttendance && _attendance.length == 3,
      ),
      ('Reject X and ask again', _hasRejectedX),
      ('View report: Present: 2 (choice 3)', _reportShowsTwoPresent),
      ('Exit with choice 4', _hasExited && _testPassed),
    ];
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: ComputerColors.codeBackground,
        border: Border.all(color: ComputerColors.purpleBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'TEST CHECKLIST',
            style: TextStyle(
              color: ComputerColors.yellow,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Use each menu choice. Enter X once during attendance, then valid P/A marks that leave exactly two students present.',
            style: TextStyle(
              color: Color(0xFFEDE8FA),
              fontSize: 10,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 8),
          for (final (label, complete) in checks)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    complete
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    color: complete
                        ? ComputerColors.green
                        : ComputerColors.purpleLight,
                    size: 14,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      label,
                      style: const TextStyle(
                        color: Color(0xFFEDE8FA),
                        fontSize: 10,
                        height: 1.2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const Spacer(),
          if (_testPassed)
            const Padding(
              padding: EdgeInsets.only(bottom: 6),
              child: Text(
                'All tests passed!',
                style: TextStyle(
                  color: ComputerColors.green,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
            ),
          Row(
            children: [
              Expanded(
                child: _actionButton(
                  key: const ValueKey('attendance-final-test-run'),
                  label: 'RUN PROGRAM',
                  onPressed: _runProgram,
                ),
              ),
              if (_testPassed) ...[
                const SizedBox(width: 6),
                Expanded(
                  child: _actionButton(
                    key: const ValueKey('attendance-final-test-continue'),
                    label: 'CONTINUE',
                    onPressed: widget.onComplete,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _actionButton({
    required Key key,
    required String label,
    required VoidCallback? onPressed,
  }) => SizedBox(
    key: key,
    height: 34,
    child: ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: ComputerColors.yellow,
        foregroundColor: ComputerColors.purpleBackground,
        disabledBackgroundColor: const Color(0xFF5C4B78),
        disabledForegroundColor: const Color(0xFFB7AFC5),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        textStyle: const TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.4,
        ),
      ),
      child: FittedBox(child: Text(label)),
    ),
  );
}

enum _ProgramInput { none, choice, studentName, attendance }

class _TerminalLine {
  const _TerminalLine(this.text, this.color);

  final String text;
  final Color color;
}
