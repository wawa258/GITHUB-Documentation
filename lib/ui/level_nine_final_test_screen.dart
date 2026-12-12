import 'package:flutter/material.dart';

import 'final_test_frame.dart';

class LevelNineFinalTestScreen extends StatefulWidget {
  const LevelNineFinalTestScreen({
    super.key,
    required this.onExit,
    required this.onComplete,
  });

  final VoidCallback onExit;
  final VoidCallback onComplete;

  @override
  State<LevelNineFinalTestScreen> createState() =>
      _LevelNineFinalTestScreenState();
}

class _LevelNineFinalTestScreenState extends State<LevelNineFinalTestScreen> {
  static const _files = <String, String>{
    'main.c': r'''#include <stdio.h>
#include "bus_functions.h"

int main() {
    int choice;
    do {
        printf("\n1. Show Seats\n2. Reserve Seat\n3. Cancel Seat\n4. Exit\n");
        printf("Choice: ");
        scanf("%d", &choice);
        getchar();
        switch (choice) {
            case 1: showSeats(); break;
            case 2: reserveSeat(); break;
            case 3: cancelSeat(); break;
            case 4: printf("Goodbye!\n"); break;
            default: printf("Invalid choice!\n");
        }
    } while (choice != 4);
    return 0;
}''',
    'bus_functions.h': r'''#ifndef BUS_FUNCTIONS_H
#define BUS_FUNCTIONS_H

#define ROWS 10
#define COLS 4

void showSeats();
void reserveSeat();
void cancelSeat();

#endif''',
    'bus_functions.c': r'''#include <stdio.h>
#include "bus_functions.h"

int seats[ROWS][COLS] = {0};

void showSeats() {
    for (int r = 0; r < ROWS; r++) {
        for (int c = 0; c < COLS; c++) {
            if (seats[r][c] == 1)
                printf("X ");
            else
                printf("0 ");
        }
        printf("\n");
    }
}

void reserveSeat() {
    int row, col;
    printf("Row: ");
    scanf("%d", &row);
    printf("Seat: ");
    scanf("%d", &col);
    if (row < 1 || row > ROWS || col < 1 || col > COLS) {
        printf("Invalid seat.\n");
        return;
    }
    if (seats[row - 1][col - 1] == 1) {
        printf("Seat is taken.\n");
        return;
    }
    seats[row - 1][col - 1] = 1;
    printf("Seat reserved.\n");
}

void cancelSeat() {
    int row, col;
    printf("Row: ");
    scanf("%d", &row);
    printf("Seat: ");
    scanf("%d", &col);
    if (row < 1 || row > ROWS || col < 1 || col > COLS) {
        printf("Invalid seat.\n");
        return;
    }
    seats[row - 1][col - 1] = 0;
    printf("Seat cancelled.\n");
}''',
  };

  final TextEditingController _inputController = TextEditingController();
  final ScrollController _terminalScrollController = ScrollController();
  final List<FinalTestLine> _terminalLines = [];
  final List<List<bool>> _seats = List.generate(
    10,
    (_) => List<bool>.filled(4, false),
  );
  String _activeTab = FinalTestFrame.terminalTab;
  _BusInput _inputMode = _BusInput.none;
  int? _pendingRow;
  bool _viewedSeats = false;
  bool _reservedTargetSeat = false;
  bool _viewedReservedSeat = false;
  bool _cancelledTargetSeat = false;
  bool _viewedCancelledSeat = false;
  bool _invalidRowRejected = false;
  bool _hasRun = false;
  bool _hasExited = false;

  bool get _testPassed =>
      _viewedSeats &&
      _reservedTargetSeat &&
      _viewedReservedSeat &&
      _cancelledTargetSeat &&
      _viewedCancelledSeat &&
      _invalidRowRejected &&
      _hasExited;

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
    _append('1. Show Seats');
    _append('2. Reserve Seat');
    _append('3. Cancel Seat');
    _append('4. Exit');
    _append('Choice:');
    _inputMode = _BusInput.choice;
  }

  void _showSeats() {
    for (var row = 0; row < _seats.length; row++) {
      _append(_seats[row].map((taken) => taken ? 'X' : '0').join(' '));
    }
    _viewedSeats = true;
    if (_reservedTargetSeat && _seats[1][2]) {
      _viewedReservedSeat = true;
    }
    if (_cancelledTargetSeat && !_seats[1][2]) {
      _viewedCancelledSeat = true;
    }
  }

  void _runProgram() {
    setState(() {
      _terminalLines.clear();
      _inputController.clear();
      for (final row in _seats) {
        row.fillRange(0, row.length, false);
      }
      _pendingRow = null;
      _viewedSeats = false;
      _reservedTargetSeat = false;
      _viewedReservedSeat = false;
      _cancelledTargetSeat = false;
      _viewedCancelledSeat = false;
      _invalidRowRejected = false;
      _hasRun = true;
      _hasExited = false;
      _showMenu();
    });
  }

  void _submitInput(String value) {
    if (!_hasRun || _inputMode == _BusInput.none) return;
    final text = value.trim();
    if (text.isEmpty) return;

    setState(() {
      _append(text, input: true);
      _inputController.clear();
      switch (_inputMode) {
        case _BusInput.choice:
          switch (text) {
            case '1':
              _showSeats();
              _showMenu();
            case '2':
              _append('Row:');
              _inputMode = _BusInput.reserveRow;
            case '3':
              _append('Row:');
              _inputMode = _BusInput.cancelRow;
            case '4':
              _append('Goodbye!');
              _hasExited = true;
              _inputMode = _BusInput.none;
            default:
              _append('Invalid choice!');
              _showMenu();
          }
        case _BusInput.reserveRow:
          _pendingRow = int.tryParse(text);
          _append('Seat:');
          _inputMode = _BusInput.reserveCol;
        case _BusInput.reserveCol:
          _updateSeat(
            row: _pendingRow,
            column: int.tryParse(text),
            reserve: true,
          );
        case _BusInput.cancelRow:
          _pendingRow = int.tryParse(text);
          _append('Seat:');
          _inputMode = _BusInput.cancelCol;
        case _BusInput.cancelCol:
          _updateSeat(
            row: _pendingRow,
            column: int.tryParse(text),
            reserve: false,
          );
        case _BusInput.none:
          break;
      }
    });
  }

  void _updateSeat({
    required int? row,
    required int? column,
    required bool reserve,
  }) {
    if (row == null ||
        column == null ||
        row < 1 ||
        row > _seats.length ||
        column < 1 ||
        column > _seats.first.length) {
      if (row == null || row < 1 || row > _seats.length) {
        _invalidRowRejected = true;
      }
      _append('Invalid seat.');
      _pendingRow = null;
      _showMenu();
      return;
    }

    final isTaken = _seats[row - 1][column - 1];
    if (reserve) {
      if (isTaken) {
        _append('Seat is taken.');
      } else {
        _seats[row - 1][column - 1] = true;
        if (row == 2 && column == 3) _reservedTargetSeat = true;
        _append('Seat reserved.');
      }
    } else if (isTaken) {
      _seats[row - 1][column - 1] = false;
      if (row == 2 && column == 3) _cancelledTargetSeat = true;
      _append('Seat cancelled.');
    } else {
      _append('Seat is already free.');
    }
    _pendingRow = null;
    _showMenu();
  }

  /// Row 2, seat 3 is booked right now.
  bool get _targetTaken => _seats[1][2];

  bool get _mustReserve =>
      !_targetTaken &&
      (!_reservedTargetSeat || !_viewedReservedSeat || !_cancelledTargetSeat);

  bool get _mustCancel =>
      _targetTaken &&
      _viewedReservedSeat &&
      (!_cancelledTargetSeat || !_viewedCancelledSeat);

  FinalTestGuide? get _guide {
    switch (_inputMode) {
      case _BusInput.choice:
        if (!_viewedSeats) {
          return const FinalTestGuide(
            '1',
            'Choice 1 shows the seats. 0 is free and X is taken.',
          );
        }
        if (_mustReserve) {
          return const FinalTestGuide(
            '2',
            'Choice 2 reserves a seat. Reserve row 2, seat 3.',
          );
        }
        if (!_viewedReservedSeat) {
          return const FinalTestGuide(
            '1',
            'Look at the seats. Row 2, seat 3 must be an X.',
          );
        }
        if (_mustCancel) {
          return const FinalTestGuide(
            '3',
            'Choice 3 cancels a seat. Cancel row 2, seat 3.',
          );
        }
        if (!_viewedCancelledSeat) {
          return const FinalTestGuide(
            '1',
            'Look at the seats again. Row 2, seat 3 must be a 0.',
          );
        }
        if (!_invalidRowRejected) {
          return const FinalTestGuide(
            '2',
            'Now try a row that does not exist. The program must say no.',
          );
        }
        return const FinalTestGuide(
          '4',
          'Everything works! Choice 4 closes the program and ends the test.',
        );
      case _BusInput.reserveRow when _mustReserve:
        return const FinalTestGuide('2', 'The row of the seat to reserve.');
      case _BusInput.cancelRow when _mustCancel:
        return const FinalTestGuide('2', 'The row of the seat to cancel.');
      case _BusInput.reserveRow:
      case _BusInput.cancelRow:
        return const FinalTestGuide(
          '15',
          'The bus has only 10 rows, so row 15 must be refused.',
        );
      case _BusInput.reserveCol when _pendingRow == 2 && _mustReserve:
      case _BusInput.cancelCol when _pendingRow == 2 && _mustCancel:
        return const FinalTestGuide('3', 'The seat in row 2.');
      case _BusInput.reserveCol:
      case _BusInput.cancelCol:
        final row = _pendingRow;
        return row == null || row < 1 || row > _seats.length
            ? const FinalTestGuide('1', 'Any seat. The row is already wrong.')
            : FinalTestGuide(
                '9',
                'Row $row is not needed now. There is no seat 9, so nothing '
                    'changes.',
              );
      case _BusInput.none:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final checklist = FinalTestChecklist(
      description: _hasExited
          ? _testPassed
                ? 'Test result: Show Seats, Reserve Seat and Cancel Seat all work. Row 2, seat 3 shows as X, then opens again after the cancel, and row 15 is rejected as an invalid seat.'
                : 'Test incomplete. Show the map, reserve and view row 2 seat 3, cancel and view it again, try row 15, then exit.'
          : 'Follow the yellow box: it always shows the next step, even after a '
                'mistake.',
      guide: _guide,
      items: [
        ('Show the seats (choice 1)', _viewedSeats),
        ('Reserve row 2, seat 3 (choice 2)', _reservedTargetSeat),
        ('Show the seats: it is an X', _viewedReservedSeat),
        ('Cancel row 2, seat 3 (choice 3)', _cancelledTargetSeat),
        ('Show the seats: it is free again', _viewedCancelledSeat),
        ('Try row 15: it is refused', _invalidRowRejected),
        ('Exit with choice 4', _hasExited),
      ],
      passed: _testPassed,
      continueKey: const ValueKey('bus-final-test-continue'),
      onContinue: widget.onComplete,
    );

    return FinalTestFrame(
      levelLabel: 'LEVEL 9 · FINAL TEST',
      title: 'Bus Seat Reservation System',
      level: 9,
      onBack: widget.onExit,
      runKey: const ValueKey('bus-final-test-run'),
      onRun: _runProgram,
      files: _files,
      activeTab: _activeTab,
      onTabSelected: (tab) => setState(() => _activeTab = tab),
      lines: _terminalLines,
      emptyMessage: 'Run main.c to begin the bus seat test.',
      terminalScrollController: _terminalScrollController,
      inputController: _inputController,
      inputKey: const ValueKey('bus-final-test-input'),
      enterKey: const ValueKey('bus-final-test-enter'),
      inputEnabled:
          _activeTab == FinalTestFrame.terminalTab &&
          _inputMode != _BusInput.none &&
          !_hasExited,
      inputHint: !_hasRun
          ? 'Run the program to begin'
          : _hasExited
          ? 'Program finished'
          : switch (_inputMode) {
              _BusInput.choice => 'Type a menu choice (1-4)',
              _BusInput.reserveRow ||
              _BusInput.cancelRow => 'Type a row number',
              _BusInput.reserveCol ||
              _BusInput.cancelCol => 'Type a seat number',
              _BusInput.none => '',
            },
      onSubmit: _submitInput,
      hasRun: _hasRun,
      finished: _hasExited,
      checklist: checklist,
    );
  }
}

enum _BusInput { none, choice, reserveRow, reserveCol, cancelRow, cancelCol }
