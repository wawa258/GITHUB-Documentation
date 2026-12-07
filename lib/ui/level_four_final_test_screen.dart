import 'package:flutter/material.dart';

import 'final_test_frame.dart';

class LevelFourFinalTestScreen extends StatefulWidget {
  const LevelFourFinalTestScreen({
    super.key,
    required this.onExit,
    required this.onComplete,
  });

  final VoidCallback onExit;
  final VoidCallback onComplete;

  @override
  State<LevelFourFinalTestScreen> createState() =>
      _LevelFourFinalTestScreenState();
}

class _LevelFourFinalTestScreenState extends State<LevelFourFinalTestScreen> {
  static const _files = <String, String>{
    'main.c': r'''#include <stdio.h>
#include "grade_functions.h"

int main() {
    int choice;

    do {
        printf("\n1. Add Grades\n2. View Grades\n3. Class Summary\n4. Exit\n");
        printf("Choice: ");
        scanf("%d", &choice);
        getchar();

        switch (choice) {
            case 1: addGrades(); break;
            case 2: viewGrades(); break;
            case 3: showSummary(); break;
            case 4: printf("Goodbye!\n"); break;
            default: printf("Invalid choice!\n");
        }
    } while (choice != 4);

    return 0;
}''',
    'grade_functions.h': r'''#ifndef GRADE_FUNCTIONS_H
#define GRADE_FUNCTIONS_H

#define MAX_STUDENTS 30

struct Student {
    char name[50];
    float grades[3];
    float average;
};

float computeAverage(float a, float b, float c);
void addGrades();
void viewGrades();
void showSummary();

#endif''',
    'grade_functions.c': r'''#include <stdio.h>
#include <string.h>
#include "grade_functions.h"

struct Student students[MAX_STUDENTS];
int studentCount = 0;

float computeAverage(float a, float b, float c) {
    return (a + b + c) / 3;
}

void addGrades() {
    if (studentCount >= MAX_STUDENTS) {
        printf("Class is full.\n");
        return;
    }
    struct Student s;
    printf("Name: ");
    fgets(s.name, sizeof(s.name), stdin);
    s.name[strcspn(s.name, "\n")] = '\0';

    for (int i = 0; i < 3; i++) {
        printf("Grade %d: ", i + 1);
        scanf("%f", &s.grades[i]);
    }
    getchar();

    s.average = computeAverage(s.grades[0], s.grades[1], s.grades[2]);
    students[studentCount] = s;
    studentCount++;
}

void viewGrades() {
    for (int i = 0; i < studentCount; i++) {
        printf("%s: %.2f\n", students[i].name, students[i].average);
    }
}

void showSummary() {
    if (studentCount == 0) {
        printf("No students yet.\n");
        return;
    }
    float total = 0;
    float highest = students[0].average;
    float lowest = students[0].average;
    for (int i = 0; i < studentCount; i++) {
        total += students[i].average;
        if (students[i].average > highest)
            highest = students[i].average;
        if (students[i].average < lowest)
            lowest = students[i].average;
    }
    printf("Class average: %.2f\n", total / studentCount);
    printf("Highest: %.2f\n", highest);
    printf("Lowest: %.2f\n", lowest);
}''',
  };

  final TextEditingController _inputController = TextEditingController();
  final ScrollController _terminalScrollController = ScrollController();
  final List<_GradeStudent> _students = [];
  final List<double> _draftGrades = [];
  final List<FinalTestLine> _terminalLines = [];
  String _activeTab = FinalTestFrame.terminalTab;
  _GradeInput _inputMode = _GradeInput.none;
  String? _draftName;
  bool _hasRun = false;
  bool _hasExited = false;
  bool _viewedCorrectGrades = false;
  bool _viewedCorrectSummary = false;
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
    _append('1. Add Grades');
    _append('2. View Grades');
    _append('3. Class Summary');
    _append('4. Exit');
    _append('Choice:');
    _inputMode = _GradeInput.choice;
  }

  void _runProgram() {
    setState(() {
      _students.clear();
      _draftGrades.clear();
      _draftName = null;
      _terminalLines.clear();
      _inputController.clear();
      _inputMode = _GradeInput.none;
      _hasRun = true;
      _hasExited = false;
      _viewedCorrectGrades = false;
      _viewedCorrectSummary = false;
      _testPassed = false;
      _append('> run', input: true);
      _showMenu();
    });
  }

  void _submitInput(String value) {
    final input = value.trim();
    if (input.isEmpty || _inputMode == _GradeInput.none || _hasExited) return;

    setState(() {
      _append('> $input', input: true);
      _inputController.clear();
      switch (_inputMode) {
        case _GradeInput.choice:
          _handleChoice(input);
        case _GradeInput.name:
          _draftName = input;
          _draftGrades.clear();
          _append('Grade 1:');
          _inputMode = _GradeInput.grade;
        case _GradeInput.grade:
          _handleGrade(input);
        case _GradeInput.none:
          break;
      }
    });
  }

  void _handleChoice(String input) {
    switch (input) {
      case '1':
        _append('Name:');
        _inputMode = _GradeInput.name;
      case '2':
        for (final student in _students) {
          _append('${student.name}: ${student.average.toStringAsFixed(2)}');
        }
        _viewedCorrectGrades =
            _students.length == 2 &&
            _students[0].name.toLowerCase() == 'ana' &&
            _students[1].name.toLowerCase() == 'ben' &&
            _students[0].average == 85 &&
            _students[1].average == 75;
        _showMenu();
      case '3':
        if (_students.isEmpty) {
          _append('No students yet.');
        } else {
          final averages = _students.map((student) => student.average);
          final total = averages.reduce((a, b) => a + b);
          final highest = averages.reduce((a, b) => a > b ? a : b);
          final lowest = averages.reduce((a, b) => a < b ? a : b);
          final classAverage = total / _students.length;
          _append('Class average: ${classAverage.toStringAsFixed(2)}');
          _append('Highest: ${highest.toStringAsFixed(2)}');
          _append('Lowest: ${lowest.toStringAsFixed(2)}');
          _viewedCorrectSummary =
              classAverage == 80 && highest == 85 && lowest == 75;
        }
        _showMenu();
      case '4':
        _append('Goodbye!');
        _inputMode = _GradeInput.none;
        _hasExited = true;
        _testPassed =
            _viewedCorrectGrades &&
            _viewedCorrectSummary &&
            _students.length == 2 &&
            _students[0].name.toLowerCase() == 'ana' &&
            _students[1].name.toLowerCase() == 'ben' &&
            _students[0].average == 85 &&
            _students[1].average == 75;
        _append(
          _testPassed
              ? 'Test result: Add Grades, View Grades and Class Summary all work. The averages match the hand calculation, and the highest grade is now correct.'
              : 'Test incomplete. Run the program and try again.',
        );
      default:
        _append('Invalid choice!');
        _showMenu();
    }
  }

  void _handleGrade(String input) {
    final grade = double.tryParse(input);
    if (grade == null || !grade.isFinite) {
      _append('Enter a valid grade:');
      return;
    }

    _draftGrades.add(grade);
    if (_draftGrades.length < 3) {
      _append('Grade ${_draftGrades.length + 1}:');
      return;
    }

    final name = _draftName!;
    final average = _draftGrades.reduce((a, b) => a + b) / 3;
    _students.add(_GradeStudent(name: name, average: average));
    _draftName = null;
    _draftGrades.clear();
    _showMenu();
  }

  @override
  Widget build(BuildContext context) {
    final inputEnabled =
        _activeTab == FinalTestFrame.terminalTab &&
        _inputMode != _GradeInput.none &&
        !_hasExited;
    return FinalTestFrame(
      levelLabel: 'LEVEL 4 · FINAL TEST',
      title: 'Student Grade System',
      level: 4,
      onBack: widget.onExit,
      runKey: const ValueKey('grade-final-test-run'),
      onRun: _runProgram,
      files: _files,
      activeTab: _activeTab,
      onTabSelected: (tab) => setState(() => _activeTab = tab),
      lines: _terminalLines,
      emptyMessage: 'Run main.c to begin the grade test.',
      terminalScrollController: _terminalScrollController,
      inputController: _inputController,
      inputKey: const ValueKey('grade-final-test-input'),
      enterKey: const ValueKey('grade-final-test-enter'),
      inputEnabled: inputEnabled,
      inputHint: !_hasRun
          ? 'Run the program to begin'
          : _hasExited
          ? 'Program finished'
          : switch (_inputMode) {
              _GradeInput.choice => 'Type a menu choice (1-4)',
              _GradeInput.name => 'Type a student name',
              _GradeInput.grade => 'Type a grade',
              _GradeInput.none => '',
            },
      onSubmit: _submitInput,
      hasRun: _hasRun,
      finished: _hasExited,
      checklist: FinalTestChecklist(
        description:
            'Type 1, Ana, 80, 85, 90; then 1, Ben, 70, 75, 80; finish with '
            '2, 3, 4.',
        items: [
          (
            'Add Ana (average 85)',
            _students.any((student) => student.name.toLowerCase() == 'ana'),
          ),
          (
            'Add Ben (average 75)',
            _students.any((student) => student.name.toLowerCase() == 'ben'),
          ),
          ('View both averages', _viewedCorrectGrades),
          ('Check class summary', _viewedCorrectSummary),
          ('Exit (4)', _hasExited && _testPassed),
        ],
        passed: _testPassed,
        continueKey: const ValueKey('grade-final-test-continue'),
        onContinue: widget.onComplete,
      ),
    );
  }
}

enum _GradeInput { none, choice, name, grade }

class _GradeStudent {
  const _GradeStudent({required this.name, required this.average});

  final String name;
  final double average;
}
