import 'package:flutter/material.dart';

import 'final_test_frame.dart';

class LevelEightFinalTestScreen extends StatefulWidget {
  const LevelEightFinalTestScreen({
    super.key,
    required this.onExit,
    required this.onComplete,
  });

  final VoidCallback onExit;
  final VoidCallback onComplete;

  @override
  State<LevelEightFinalTestScreen> createState() =>
      _LevelEightFinalTestScreenState();
}

class _LevelEightFinalTestScreenState extends State<LevelEightFinalTestScreen> {
  static const _files = <String, String>{
    'main.c': r'''#include <stdio.h>
#include "hotel_functions.h"

int main() {
    int choice;
    do {
        printf("\n1. View Rooms\n2. Reserve Room\n3. Check Out\n4. Exit\n");
        printf("Choice: ");
        scanf("%d", &choice);
        getchar();
        switch (choice) {
            case 1: viewRooms(); break;
            case 2: reserveRoom(); break;
            case 3: checkOut(); break;
            case 4: printf("Goodbye!\n"); break;
            default: printf("Invalid choice!\n");
        }
    } while (choice != 4);
    return 0;
}''',
    'hotel_functions.h': r'''#ifndef HOTEL_FUNCTIONS_H
#define HOTEL_FUNCTIONS_H

#define MAX_ROOMS 10

struct Room {
    int number;
    float rate;
    int occupied;
    int nights;
};

void viewRooms();
void reserveRoom();
void checkOut();

#endif''',
    'hotel_functions.c': r'''#include <stdio.h>
#include "hotel_functions.h"

struct Room rooms[MAX_ROOMS] = {
    {101, 1000, 0, 0},
    {102, 1200, 0, 0}
};
int roomCount = 2;

void viewRooms() {
    for (int i = 0; i < roomCount; i++) {
        printf("Room %d (%.0f/night): ", rooms[i].number, rooms[i].rate);
        if (rooms[i].occupied == 0)
            printf("Available\n");
        else
            printf("Occupied\n");
    }
}

void reserveRoom() {
    int num, nights;
    printf("Room number: ");
    scanf("%d", &num);
    if (rooms[num - 101].occupied == 1) {
        printf("Room is occupied.\n");
        return;
    }
    printf("Nights: ");
    scanf("%d", &nights);
    rooms[num - 101].occupied = 1;
    rooms[num - 101].nights = nights;
    printf("Room reserved!\n");
}

void checkOut() {
    int num;
    printf("Room number: ");
    scanf("%d", &num);
    float bill = rooms[num - 101].nights * rooms[num - 101].rate;
    printf("Total bill: %.2f\n", bill);
    rooms[num - 101].occupied = 0;
}''',
  };

  final TextEditingController _inputController = TextEditingController();
  final ScrollController _terminalScrollController = ScrollController();
  final List<FinalTestLine> _terminalLines = [];
  final List<_HotelRoom> _rooms = [
    _HotelRoom(number: 101, rate: 1000),
    _HotelRoom(number: 102, rate: 1200),
  ];
  String _activeTab = FinalTestFrame.terminalTab;
  _HotelInput _inputMode = _HotelInput.none;
  _HotelRoom? _roomBeingReserved;
  bool _viewedRooms = false;
  bool _reservationSucceeded = false;
  bool _secondReservationRejected = false;
  bool _checkoutCompleted = false;
  bool _viewedRoomAvailableAfterCheckout = false;
  bool _hasRun = false;
  bool _hasExited = false;

  bool get _testPassed =>
      _viewedRooms &&
      _reservationSucceeded &&
      _secondReservationRejected &&
      _checkoutCompleted &&
      _viewedRoomAvailableAfterCheckout &&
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
    _append('1. View Rooms');
    _append('2. Reserve Room');
    _append('3. Check Out');
    _append('4. Exit');
    _append('Choice:');
    _inputMode = _HotelInput.choice;
  }

  void _runProgram() {
    setState(() {
      _terminalLines.clear();
      _inputController.clear();
      _rooms
        ..clear()
        ..addAll([
          _HotelRoom(number: 101, rate: 1000),
          _HotelRoom(number: 102, rate: 1200),
        ]);
      _roomBeingReserved = null;
      _viewedRooms = false;
      _reservationSucceeded = false;
      _secondReservationRejected = false;
      _checkoutCompleted = false;
      _viewedRoomAvailableAfterCheckout = false;
      _hasRun = true;
      _hasExited = false;
      _showMenu();
    });
  }

  void _submitInput(String value) {
    if (!_hasRun || _inputMode == _HotelInput.none) return;
    final text = value.trim();
    if (text.isEmpty) return;

    setState(() {
      _append(text, input: true);
      _inputController.clear();

      switch (_inputMode) {
        case _HotelInput.choice:
          switch (text) {
            case '1':
              for (final room in _rooms) {
                _append(
                  'Room ${room.number} (${room.rate.toStringAsFixed(0)}/night): '
                  '${room.occupied ? 'Occupied' : 'Available'}',
                );
              }
              _viewedRooms = true;
              if (_checkoutCompleted &&
                  _rooms.firstWhere((room) => room.number == 101).occupied ==
                      false) {
                _viewedRoomAvailableAfterCheckout = true;
              }
              _showMenu();
            case '2':
              _append('Room number:');
              _inputMode = _HotelInput.reserveRoomNumber;
            case '3':
              _append('Room number:');
              _inputMode = _HotelInput.checkoutRoomNumber;
            case '4':
              _append('Goodbye!');
              _hasExited = true;
              _inputMode = _HotelInput.none;
            default:
              _append('Invalid choice!');
              _showMenu();
          }
        case _HotelInput.reserveRoomNumber:
          final roomNumber = int.tryParse(text);
          final room = _rooms
              .where((room) => room.number == roomNumber)
              .firstOrNull;
          if (room == null) {
            _append('Room not found.');
            _showMenu();
          } else if (room.occupied) {
            if (room.number == 101) _secondReservationRejected = true;
            _append('Room is occupied.');
            _showMenu();
          } else {
            _roomBeingReserved = room;
            _append('Nights:');
            _inputMode = _HotelInput.nights;
          }
        case _HotelInput.nights:
          final nights = int.tryParse(text);
          if (nights == null || nights <= 0) {
            _append('Enter a valid number of nights:');
            return;
          }
          final room = _roomBeingReserved!;
          room
            ..occupied = true
            ..nights = nights;
          if (room.number == 101 && nights == 3) {
            _reservationSucceeded = true;
          }
          _append('Room reserved!');
          _roomBeingReserved = null;
          _showMenu();
        case _HotelInput.checkoutRoomNumber:
          final roomNumber = int.tryParse(text);
          final room = _rooms
              .where((room) => room.number == roomNumber)
              .firstOrNull;
          if (room == null) {
            _append('Room not found.');
          } else if (!room.occupied) {
            _append('Room is not occupied.');
          } else {
            final bill = room.nights * room.rate;
            _append('Total bill: ${bill.toStringAsFixed(2)}');
            room
              ..occupied = false
              ..nights = 0;
            if (room.number == 101 && bill == 3000) {
              _checkoutCompleted = true;
            }
          }
          _showMenu();
        case _HotelInput.none:
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final checklist = FinalTestChecklist(
      description: _hasExited
          ? _testPassed
                ? 'Test result: View Rooms, Reserve Room and Check Out all work. The second booking of room 101 is refused, the bill is 3 × 1000 = 3000.00, and the room is free again after check-out.'
                : 'Test incomplete. View rooms, reserve room 101 for 3 nights, try reserving it again, check it out, view its free status, then exit.'
          : 'View rooms, reserve room 101 twice, check out, and verify it is available again.',
      items: [
        ('View the room list', _viewedRooms),
        ('Reserve room 101 for 3 nights', _reservationSucceeded),
        ('Reject the duplicate reservation', _secondReservationRejected),
        ('Calculate the 3000.00 bill', _checkoutCompleted),
        ('Show room 101 available again', _viewedRoomAvailableAfterCheckout),
        ('Exit the menu', _hasExited),
      ],
      passed: _testPassed,
      continueKey: const ValueKey('hotel-final-test-continue'),
      onContinue: widget.onComplete,
    );

    return FinalTestFrame(
      levelLabel: 'LEVEL 8 · FINAL TEST',
      title: 'Hotel Reservation System',
      level: 8,
      onBack: widget.onExit,
      runKey: const ValueKey('hotel-final-test-run'),
      onRun: _runProgram,
      files: _files,
      activeTab: _activeTab,
      onTabSelected: (tab) => setState(() => _activeTab = tab),
      lines: _terminalLines,
      emptyMessage: 'Run main.c to begin the hotel reservation test.',
      terminalScrollController: _terminalScrollController,
      inputController: _inputController,
      inputKey: const ValueKey('hotel-final-test-input'),
      enterKey: const ValueKey('hotel-final-test-enter'),
      inputEnabled:
          _activeTab == FinalTestFrame.terminalTab &&
          _inputMode != _HotelInput.none &&
          !_hasExited,
      inputHint: !_hasRun
          ? 'Run the program to begin'
          : _hasExited
          ? 'Program finished'
          : switch (_inputMode) {
              _HotelInput.choice => 'Type a menu choice (1-4)',
              _HotelInput.reserveRoomNumber => 'Type a room number',
              _HotelInput.nights => 'Type the number of nights',
              _HotelInput.checkoutRoomNumber => 'Type a room number',
              _HotelInput.none => '',
            },
      onSubmit: _submitInput,
      hasRun: _hasRun,
      finished: _hasExited,
      checklist: _hasExited ? checklist : null,
    );
  }
}

enum _HotelInput { none, choice, reserveRoomNumber, nights, checkoutRoomNumber }

class _HotelRoom {
  _HotelRoom({required this.number, required this.rate});

  final int number;
  final double rate;
  bool occupied = false;
  int nights = 0;
}
