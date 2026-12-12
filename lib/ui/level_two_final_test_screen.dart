import 'package:flutter/material.dart';

import 'final_test_frame.dart';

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
  final List<FinalTestLine> _terminalLines = [];
  String _activeTab = FinalTestFrame.terminalTab;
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
                  _students.length >= 3 &&
                  _presentCount == 2 &&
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

  int get _presentCount =>
      _attendance.where((status) => status == 'P').length;

  bool get _marked => _usedMarkAttendance && _presentCount == 2;

  static const _exampleStudents = ['Maria Santos', 'Juan Cruz', 'Ana Diaz'];

  FinalTestGuide? get _guide {
    switch (_inputMode) {
      case _ProgramInput.choice:
        if (_students.length < 3) {
          return FinalTestGuide(
            '1',
            'Choice 1 adds a student. You need three '
                '(${_students.length} so far).',
          );
        }
        if (!_marked || !_hasRejectedX) {
          return const FinalTestGuide(
            '2',
            'Choice 2 asks who is present (P) and who is absent (A).',
          );
        }
        if (!_reportShowsTwoPresent) {
          return const FinalTestGuide(
            '3',
            'Choice 3 shows the report. It must say 2 students are present.',
          );
        }
        return const FinalTestGuide(
          '4',
          'Everything works! Choice 4 closes the program and ends the test.',
        );
      case _ProgramInput.studentName:
        return FinalTestGuide(
          _exampleStudents[_students.length % _exampleStudents.length],
          'This is the student\u2019s name. You can also type your own.',
        );
      case _ProgramInput.attendance:
        final name = _students[_studentToMark];
        if (!_hasRejectedX) {
          return const FinalTestGuide(
            'X',
            'X is wrong on purpose. The program must refuse it and ask again.',
          );
        }
        final present = _attendance
            .take(_studentToMark)
            .where((status) => status == 'P')
            .length;
        return present < 2
            ? FinalTestGuide('P', '$name is present. Mark two students P.')
            : FinalTestGuide('A', '$name is absent. Two are already present.');
      case _ProgramInput.none:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final inputEnabled =
        _activeTab == FinalTestFrame.terminalTab &&
        _inputMode != _ProgramInput.none &&
        !_hasExited;
    return FinalTestFrame(
      levelLabel: 'LEVEL 2 · FINAL TEST',
      title: 'Student Attendance System',
      level: 2,
      onBack: widget.onExit,
      runKey: const ValueKey('attendance-final-test-run'),
      onRun: _runProgram,
      files: _files,
      activeTab: _activeTab,
      onTabSelected: (tab) => setState(() => _activeTab = tab),
      lines: _terminalLines,
      emptyMessage: 'Run the attendance program to begin the test.',
      terminalScrollController: _terminalScrollController,
      inputController: _inputController,
      inputKey: const ValueKey('attendance-final-test-input'),
      enterKey: const ValueKey('attendance-final-test-enter'),
      inputEnabled: inputEnabled,
      inputHint: !_hasRun
          ? 'Run the program to begin'
          : _hasExited
          ? 'Program finished'
          : switch (_inputMode) {
              _ProgramInput.choice => 'Type a menu choice (1-4)',
              _ProgramInput.studentName => 'Type a student name',
              _ProgramInput.attendance => 'Type P or A (try X once)',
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
          ('Add three students (choice 1)', _students.length >= 3),
          ('Mark two of them present (choice 2)', _marked),
          ('Type X once: it must be refused', _hasRejectedX),
          ('View report: Present: 2 (choice 3)', _reportShowsTwoPresent),
          ('Exit with choice 4', _hasExited && _testPassed),
        ],
        passed: _testPassed,
        continueKey: const ValueKey('attendance-final-test-continue'),
        onContinue: widget.onComplete,
      ),
    );
  }
}

enum _ProgramInput { none, choice, studentName, attendance }
