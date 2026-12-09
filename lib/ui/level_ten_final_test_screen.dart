import 'package:flutter/material.dart';

import 'final_test_frame.dart';

class LevelTenFinalTestScreen extends StatefulWidget {
  const LevelTenFinalTestScreen({
    super.key,
    required this.onExit,
    required this.onComplete,
  });

  final VoidCallback onExit;
  final VoidCallback onComplete;

  @override
  State<LevelTenFinalTestScreen> createState() =>
      _LevelTenFinalTestScreenState();
}

class _LevelTenFinalTestScreenState extends State<LevelTenFinalTestScreen> {
  static const _files = <String, String>{
    'main.c': r'''#include <stdio.h>
#include "airplane_functions.h"

int main() {
    int choice;
    do {
        printf("\n1. Show Seat Map\n2. Book Ticket\n3. Cancel Ticket\n4. Save Flight\n5. Exit\n");
        printf("Choice: ");
        scanf("%d", &choice);
        getchar();
        switch (choice) {
            case 1: showSeatMap(); break;
            case 2: bookTicket(); break;
            case 3: cancelTicket(); break;
            case 4: saveFlight(); break;
            case 5: printf("Goodbye!\n"); break;
            default: printf("Invalid choice!\n");
        }
    } while (choice != 5);
    return 0;
}''',
    'airplane_functions.h': r'''#ifndef AIRPLANE_FUNCTIONS_H
#define AIRPLANE_FUNCTIONS_H

#define ROWS 6
#define COLS 4
#define BUSINESS_PRICE 5000.0
#define ECONOMY_PRICE 2000.0

struct Ticket {
    char name[50];
    int row;
    int col;
    char seatClass;
    float price;
};

void showSeatMap();
void bookTicket();
void cancelTicket();
void saveFlight();

#endif''',
    'airplane_functions.c': r'''#include <stdio.h>
#include <string.h>
#include "airplane_functions.h"

int taken[ROWS][COLS] = {0};
struct Ticket tickets[ROWS * COLS];
int ticketCount = 0;

void showSeatMap() {
    for (int r = 0; r < ROWS; r++) {
        printf("Row %d: ", r + 1);
        for (int c = 0; c < COLS; c++) {
            printf("%s ", taken[r][c] ? "X" : ".");
        }
        printf("\n");
    }
}

void bookTicket() {
    struct Ticket t;
    printf("Passenger name: ");
    fgets(t.name, sizeof(t.name), stdin);
    t.name[strcspn(t.name, "\n")] = '\0';
    printf("Row and seat: ");
    scanf("%d %d", &t.row, &t.col);
    printf("Class (B/E): ");
    scanf(" %c", &t.seatClass);
    getchar();
    if (t.seatClass == 'B')
        t.price = BUSINESS_PRICE;
    else
        t.price = ECONOMY_PRICE;
    taken[t.row - 1][t.col - 1] = 1;
    tickets[ticketCount++] = t;
}

void cancelTicket() {
    int row, col;
    printf("Row and seat: ");
    scanf("%d %d", &row, &col);
    getchar();
    taken[row - 1][col - 1] = 0;
}

void saveFlight() {
    FILE *f = fopen("flight.txt", "w");
    for (int i = 0; i < ticketCount; i++) {
        fprintf(f, "%s %d %d %c %.2f\n", tickets[i].name,
                tickets[i].row, tickets[i].col,
                tickets[i].seatClass, tickets[i].price);
    }
    fclose(f);
    printf("Flight saved.\n");
}''',
  };

  final TextEditingController _inputController = TextEditingController();
  final ScrollController _terminalScrollController = ScrollController();
  final List<FinalTestLine> _terminalLines = [];
  final List<List<bool>> _seats = List.generate(
    6,
    (_) => List<bool>.filled(4, false),
  );
  final List<_FlightTicket> _tickets = [];
  String _activeTab = FinalTestFrame.terminalTab;
  _AirlineInput _inputMode = _AirlineInput.none;
  String _draftName = '';
  int? _draftRow;
  int? _draftColumn;
  int? _cancelRow;
  int? _cancelColumn;
  bool _bookedBusiness = false;
  bool _bookedEconomy = false;
  bool _viewedBookedMap = false;
  bool _cancelledTicket = false;
  bool _viewedUpdatedMap = false;
  bool _savedFlight = false;
  int _savedTicketCount = 0;
  bool _hasRun = false;
  bool _hasExited = false;

  bool get _testPassed =>
      _bookedBusiness &&
      _bookedEconomy &&
      _viewedBookedMap &&
      _cancelledTicket &&
      _viewedUpdatedMap &&
      _savedFlight &&
      _savedTicketCount == 1 &&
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
    _append('1. Show Seat Map');
    _append('2. Book Ticket');
    _append('3. Cancel Ticket');
    _append('4. Save Flight');
    _append('5. Exit');
    _append('Choice:');
    _inputMode = _AirlineInput.choice;
  }

  void _showSeatMap() {
    for (var row = 0; row < _seats.length; row++) {
      _append(
        'Row ${row + 1}: ${_seats[row].map((taken) => taken ? 'X' : '.').join(' ')}',
      );
    }
    if (_bookedBusiness &&
        _bookedEconomy &&
        _tickets.any((ticket) => ticket.seatClass == 'B') &&
        _tickets.any((ticket) => ticket.seatClass == 'E')) {
      _viewedBookedMap = true;
    }
    if (_cancelledTicket &&
        _tickets.length == 1 &&
        _cancelRow != null &&
        _cancelColumn != null &&
        !_seats[_cancelRow! - 1][_cancelColumn! - 1] &&
        _tickets.every((ticket) => _seats[ticket.row - 1][ticket.col - 1])) {
      _viewedUpdatedMap = true;
    }
  }

  void _runProgram() {
    setState(() {
      _terminalLines.clear();
      _inputController.clear();
      for (final row in _seats) {
        row.fillRange(0, row.length, false);
      }
      _tickets.clear();
      _draftName = '';
      _draftRow = null;
      _draftColumn = null;
      _cancelRow = null;
      _cancelColumn = null;
      _bookedBusiness = false;
      _bookedEconomy = false;
      _viewedBookedMap = false;
      _cancelledTicket = false;
      _viewedUpdatedMap = false;
      _savedFlight = false;
      _savedTicketCount = 0;
      _hasRun = true;
      _hasExited = false;
      _showMenu();
    });
  }

  void _submitInput(String value) {
    if (!_hasRun || _inputMode == _AirlineInput.none) return;
    final text = value.trim();
    if (text.isEmpty) return;

    setState(() {
      _append(text, input: true);
      _inputController.clear();
      switch (_inputMode) {
        case _AirlineInput.choice:
          switch (text) {
            case '1':
              _showSeatMap();
              _showMenu();
            case '2':
              _draftName = '';
              _append('Passenger name:');
              _inputMode = _AirlineInput.name;
            case '3':
              _append('Row and seat:');
              _inputMode = _AirlineInput.cancelSeat;
            case '4':
              _savedTicketCount = _tickets.length;
              _savedFlight = true;
              _append('Flight saved.');
              _showMenu();
            case '5':
              _append('Goodbye!');
              _hasExited = true;
              _inputMode = _AirlineInput.none;
            default:
              _append('Invalid choice!');
              _showMenu();
          }
        case _AirlineInput.name:
          _draftName = text;
          _append('Row and seat:');
          _inputMode = _AirlineInput.bookSeat;
        case _AirlineInput.bookSeat:
          final values = text.split(RegExp(r'\s+'));
          if (values.length != 2) {
            _append('Enter a row and seat number:');
            return;
          }
          _draftRow = int.tryParse(values[0]);
          _draftColumn = int.tryParse(values[1]);
          if (!_validSeat(_draftRow, _draftColumn)) {
            _append('Invalid seat.');
            _showMenu();
            return;
          }
          if (_seats[_draftRow! - 1][_draftColumn! - 1]) {
            _append('Seat is taken.');
            _showMenu();
            return;
          }
          _append('Class (B/E):');
          _inputMode = _AirlineInput.seatClass;
        case _AirlineInput.seatClass:
          final seatClass = text.toUpperCase();
          if (seatClass != 'B' && seatClass != 'E') {
            _append('Enter B or E:');
            return;
          }
          final row = _draftRow!;
          final column = _draftColumn!;
          final classCode = seatClass;
          _seats[row - 1][column - 1] = true;
          _tickets.add(
            _FlightTicket(
              name: _draftName,
              row: row,
              col: column,
              seatClass: classCode,
              price: classCode == 'B' ? 5000 : 2000,
            ),
          );
          _bookedBusiness |= classCode == 'B';
          _bookedEconomy |= classCode == 'E';
          _savedFlight = false;
          _append('Ticket booked.');
          _showMenu();
        case _AirlineInput.cancelSeat:
          final values = text.split(RegExp(r'\s+'));
          if (values.length != 2) {
            _append('Enter a row and seat number:');
            return;
          }
          final row = int.tryParse(values[0]);
          final column = int.tryParse(values[1]);
          if (!_validSeat(row, column)) {
            _append('Invalid seat.');
            _showMenu();
            return;
          }
          final ticketIndex = _tickets.indexWhere(
            (ticket) => ticket.row == row && ticket.col == column,
          );
          if (ticketIndex < 0) {
            _append('No ticket found for that seat.');
            _showMenu();
            return;
          }
          _tickets.removeAt(ticketIndex);
          _seats[row! - 1][column! - 1] = false;
          _cancelRow = row;
          _cancelColumn = column;
          _cancelledTicket = true;
          _savedFlight = false;
          _append('Ticket cancelled.');
          _showMenu();
        case _AirlineInput.none:
          break;
      }
    });
  }

  bool _validSeat(int? row, int? column) =>
      row != null &&
      column != null &&
      row >= 1 &&
      row <= _seats.length &&
      column >= 1 &&
      column <= _seats.first.length;

  @override
  Widget build(BuildContext context) {
    final checklist = FinalTestChecklist(
      description: _hasExited
          ? _testPassed
                ? 'Test result: Show Seat Map, Book Ticket, Cancel Ticket and Save Flight all work. The map shows the booked seats, the cancelled seat is freed, and the flight is saved. The whole airport system passes.'
                : 'Test incomplete. Book a business and economy ticket, view the map, cancel one, view it again, save the flight, then exit.'
          : 'Book both fare classes, cancel one ticket, view the updated map, and save.',
      items: [
        ('Book business ticket', _bookedBusiness),
        ('Book economy ticket', _bookedEconomy),
        ('View booked seats', _viewedBookedMap),
        ('Cancel a ticket', _cancelledTicket),
        ('View the freed seat', _viewedUpdatedMap),
        ('Save the flight', _savedFlight && _savedTicketCount == 1),
        ('Exit the menu', _hasExited),
      ],
      passed: _testPassed,
      continueKey: const ValueKey('airplane-final-test-continue'),
      onContinue: widget.onComplete,
    );

    return FinalTestFrame(
      levelLabel: 'LEVEL 10 · FINAL TEST',
      title: 'Airplane Seat Reservation System',
      level: 10,
      onBack: widget.onExit,
      runKey: const ValueKey('airplane-final-test-run'),
      onRun: _runProgram,
      files: _files,
      activeTab: _activeTab,
      onTabSelected: (tab) => setState(() => _activeTab = tab),
      lines: _terminalLines,
      emptyMessage: 'Run main.c to begin the airplane system test.',
      terminalScrollController: _terminalScrollController,
      inputController: _inputController,
      inputKey: const ValueKey('airplane-final-test-input'),
      enterKey: const ValueKey('airplane-final-test-enter'),
      inputEnabled:
          _activeTab == FinalTestFrame.terminalTab &&
          _inputMode != _AirlineInput.none &&
          !_hasExited,
      inputHint: !_hasRun
          ? 'Run the program to begin'
          : _hasExited
          ? 'Program finished'
          : switch (_inputMode) {
              _AirlineInput.choice => 'Type a menu choice (1-5)',
              _AirlineInput.name => 'Type a passenger name',
              _AirlineInput.bookSeat => 'Type row and seat (e.g. 1 1)',
              _AirlineInput.seatClass => 'Type B or E',
              _AirlineInput.cancelSeat => 'Type row and seat (e.g. 1 1)',
              _AirlineInput.none => '',
            },
      onSubmit: _submitInput,
      hasRun: _hasRun,
      finished: _hasExited,
      checklist: _hasExited ? checklist : null,
    );
  }
}

enum _AirlineInput { none, choice, name, bookSeat, seatClass, cancelSeat }

class _FlightTicket {
  const _FlightTicket({
    required this.name,
    required this.row,
    required this.col,
    required this.seatClass,
    required this.price,
  });

  final String name;
  final int row;
  final int col;
  final String seatClass;
  final double price;
}
