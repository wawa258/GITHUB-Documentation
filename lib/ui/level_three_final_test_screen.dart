import 'package:flutter/material.dart';

import 'final_test_frame.dart';

class LevelThreeFinalTestScreen extends StatefulWidget {
  const LevelThreeFinalTestScreen({
    super.key,
    required this.onExit,
    required this.onComplete,
  });

  final VoidCallback onExit;
  final VoidCallback onComplete;

  @override
  State<LevelThreeFinalTestScreen> createState() =>
      _LevelThreeFinalTestScreenState();
}

class _LevelThreeFinalTestScreenState extends State<LevelThreeFinalTestScreen> {
  static const _files = <String, String>{
    'main.c': r'''#include <stdio.h>
#include "appointment_functions.h"

int main() {
    int choice;

    do {
        printf("\n1. Book\n2. View\n3. Search\n4. Cancel\n5. Exit\n");
        printf("Choice: ");
        scanf("%d", &choice);
        getchar();

        switch (choice) {
            case 1: bookAppointment(); break;
            case 2: viewAppointments(); break;
            case 3: searchAppointment(); break;
            case 4: cancelAppointment(); break;
            case 5: printf("Goodbye!\n"); break;
            default: printf("Invalid choice!\n");
        }
    } while (choice != 5);

    return 0;
}''',
    'appointment_functions.h': r'''#ifndef APPOINTMENT_FUNCTIONS_H
#define APPOINTMENT_FUNCTIONS_H

#define MAX_APPOINTMENTS 100

struct Appointment {
    int id;
    char patientName[50];
    int age;
    char doctor[50];
    char date[20];
    char time[20];
    char reason[100];
    int active;
};

void bookAppointment();
void viewAppointments();
void searchAppointment();
void cancelAppointment();

#endif''',
    'appointment_functions.c': r'''#include <stdio.h>
#include <string.h>
#include "appointment_functions.h"

struct Appointment appointments[MAX_APPOINTMENTS];
int appointmentCount = 0;

void clearInput() {
    int ch;
    while ((ch = getchar()) != '\n' && ch != EOF) { }
}

void bookAppointment() {
    if (appointmentCount >= MAX_APPOINTMENTS) {
        printf("Appointment list is full.\n");
        return;
    }
    struct Appointment a;
    a.id = appointmentCount + 1;
    a.active = 1;

    printf("Patient Name: ");
    fgets(a.patientName, sizeof(a.patientName), stdin);
    a.patientName[strcspn(a.patientName, "\n")] = '\0';

    printf("Age: ");
    scanf("%d", &a.age);
    clearInput();

    printf("Doctor: ");
    fgets(a.doctor, sizeof(a.doctor), stdin);
    a.patientName[strcspn(a.patientName, "\n")] = '\0';
    printf("Date: ");
    fgets(a.date, sizeof(a.date), stdin);
    a.date[strcspn(a.date, "\n")] = '\0';
    printf("Time: ");
    fgets(a.time, sizeof(a.time), stdin);
    a.time[strcspn(a.time, "\n")] = '\0';
    printf("Reason: ");
    fgets(a.reason, sizeof(a.reason), stdin);
    a.reason[strcspn(a.reason, "\n")] = '\0';

    appointments[appointmentCount] = a;
    appointmentCount++;
    printf("Appointment booked! ID %d\n", a.id);
}

void viewAppointments() {
    int found = 0;
    for (int i = 0; i < appointmentCount; i++) {
        if (appointments[i].active == 1) {
            printf("ID %d: %s\n", appointments[i].id, appointments[i].patientName);
            found = 1;
        }
    }
    if (!found)
        printf("No active appointments found.\n");
}

void searchAppointment() {
    char name[50];
    int found = 0;

    printf("Enter patient name: ");
    fgets(name, sizeof(name), stdin);
    name[strcspn(name, "\n")] = '\0';

    for (int i = 0; i < appointmentCount; i++) {
        if (appointments[i].active == 1 &&
            strstr(appointments[i].patientName, name) != NULL) {
            printf("ID %d: %s\n", appointments[i].id, appointments[i].patientName);
            found = 1;
        }
    }
    if (!found)
        printf("No appointment found.\n");
}

void cancelAppointment() {
    int id;
    printf("Enter Appointment ID: ");
    scanf("%d", &id);
    clearInput();
    for (int i = 0; i < appointmentCount; i++) {
        if (appointments[i].id == id) {
            appointments[i].active = 0;
            printf("Appointment cancelled.\n");
            return;
        }
    }
    printf("Appointment not found.\n");
}''',
  };

  static const _bookingPrompts = <String>[
    'Patient Name:',
    'Age:',
    'Doctor:',
    'Date:',
    'Time:',
    'Reason:',
  ];

  final TextEditingController _inputController = TextEditingController();
  final ScrollController _terminalScrollController = ScrollController();
  final List<_ClinicAppointment> _appointments = [];
  final List<String> _draftDetails = [];
  final List<FinalTestLine> _terminalLines = [];
  String _activeTab = FinalTestFrame.terminalTab;
  _ClinicInput _inputMode = _ClinicInput.none;
  bool _viewedBothAppointments = false;
  bool _searchedAna = false;
  bool _cancelledBen = false;
  bool _viewedOnlyAna = false;
  bool _hasRun = false;
  bool _hasExited = false;
  bool _testPassed = false;

  bool _isAna(String name) => name.toLowerCase().contains('ana');

  bool _isBen(String name) =>
      !_isAna(name) && name.toLowerCase().contains('ben');

  List<_ClinicAppointment> get _active =>
      _appointments.where((appointment) => appointment.active).toList();

  _ClinicAppointment? get _activeAna => _active
      .where((appointment) => _isAna(appointment.patientName))
      .firstOrNull;

  _ClinicAppointment? get _activeBen => _active
      .where((appointment) => _isBen(appointment.patientName))
      .firstOrNull;

  /// Who still has to be booked for the next step, or null.
  String? get _toBook {
    if (_activeAna == null) return 'Ana Rivera';
    if (_activeBen == null && (!_viewedBothAppointments || !_cancelledBen)) {
      return 'Ben Cruz';
    }
    return null;
  }

  /// The booking to cancel next: Ben's, then any extra one.
  _ClinicAppointment? get _toCancel {
    if (!_viewedBothAppointments || !_searchedAna) return null;
    final ana = _activeAna;
    return _activeBen ??
        _active
            .where((appointment) => !identical(appointment, ana))
            .firstOrNull;
  }

  FinalTestGuide? get _guide {
    final name = _draftDetails.isEmpty ? '' : _draftDetails.first;
    final ben = _isBen(name);
    switch (_inputMode) {
      case _ClinicInput.choice:
        if (_toBook case final person?) {
          return FinalTestGuide('1', 'Choice 1 books a patient. Book $person.');
        }
        if (!_viewedBothAppointments) {
          return const FinalTestGuide(
            '2',
            'Choice 2 shows the bookings. Ana and Ben must both be there.',
          );
        }
        if (!_searchedAna) {
          return const FinalTestGuide(
            '3',
            'Choice 3 searches for a patient. Look for Ana.',
          );
        }
        if (_toCancel case final booking?) {
          return FinalTestGuide(
            '4',
            'Choice 4 cancels a booking. Cancel ${booking.patientName} '
                '(ID ${booking.id}).',
          );
        }
        if (!_viewedOnlyAna) {
          return const FinalTestGuide(
            '2',
            'Look at the bookings again. Only Ana should be left.',
          );
        }
        return const FinalTestGuide(
          '5',
          'Everything works! Choice 5 closes the program and ends the test.',
        );
      case _ClinicInput.patientName:
        return FinalTestGuide(
          _toBook ?? 'Carla Reyes',
          'This is the patient\u2019s name.',
        );
      case _ClinicInput.age:
        return FinalTestGuide(
          ben ? '42' : '34',
          'The age of $name, as a number.',
        );
      case _ClinicInput.doctor:
        return FinalTestGuide('Dr. Reyes', 'The doctor $name will see.');
      case _ClinicInput.date:
        return const FinalTestGuide('2026-12-15', 'The day of the visit.');
      case _ClinicInput.time:
        return FinalTestGuide(
          ben ? '09:30 AM' : '09:00 AM',
          'The time of the visit.',
        );
      case _ClinicInput.reason:
        return FinalTestGuide(
          ben ? 'Follow-up' : 'Checkup',
          'Why $name needs the doctor. This is the last question.',
        );
      case _ClinicInput.searchName:
        final ana = _activeAna?.patientName;
        return FinalTestGuide(
          ana?.split(' ').firstWhere(_isAna, orElse: () => ana) ?? 'Ana',
          'The program must find Ana. Use the same capital letters.',
        );
      case _ClinicInput.appointmentId:
        final booking = _toCancel;
        return booking == null
            ? const FinalTestGuide(
                '0',
                'Nothing needs to be cancelled yet. 0 goes back to the menu.',
              )
            : FinalTestGuide(
                '${booking.id}',
                'This is the ID of ${booking.patientName}.',
              );
      case _ClinicInput.none:
        return null;
    }
  }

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
    _append('1. Book');
    _append('2. View');
    _append('3. Search');
    _append('4. Cancel');
    _append('5. Exit');
    _append('Choice:');
    _inputMode = _ClinicInput.choice;
  }

  void _runProgram() {
    setState(() {
      _appointments.clear();
      _draftDetails.clear();
      _terminalLines.clear();
      _inputController.clear();
      _viewedBothAppointments = false;
      _searchedAna = false;
      _cancelledBen = false;
      _viewedOnlyAna = false;
      _hasRun = true;
      _hasExited = false;
      _testPassed = false;
      _append('> run', input: true);
      _showMenu();
    });
  }

  void _submitInput(String value) {
    final input = value.trim();
    if (input.isEmpty || _inputMode == _ClinicInput.none || _hasExited) return;

    setState(() {
      _append('> $input', input: true);
      _inputController.clear();
      switch (_inputMode) {
        case _ClinicInput.choice:
          _handleChoice(input);
        case _ClinicInput.patientName:
        case _ClinicInput.age:
        case _ClinicInput.doctor:
        case _ClinicInput.date:
        case _ClinicInput.time:
        case _ClinicInput.reason:
          _handleBookingDetail(input);
        case _ClinicInput.searchName:
          _handleSearch(input);
        case _ClinicInput.appointmentId:
          _handleCancel(input);
        case _ClinicInput.none:
          break;
      }
    });
  }

  void _handleChoice(String input) {
    switch (input) {
      case '1':
        if (_appointments.length >= 100) {
          _append('Appointment list is full.');
          _showMenu();
        } else {
          _draftDetails.clear();
          _append(_bookingPrompts.first);
          _inputMode = _ClinicInput.patientName;
        }
      case '2':
        final active = _appointments
            .where((appointment) => appointment.active)
            .toList();
        if (active.isEmpty) {
          _append('No active appointments found.');
        } else {
          for (final appointment in active) {
            _append('ID ${appointment.id}: ${appointment.patientName}');
          }
        }
        if (active.length >= 2 &&
            active.any((appointment) => _isAna(appointment.patientName)) &&
            active.any((appointment) => _isBen(appointment.patientName))) {
          _viewedBothAppointments = true;
        }
        if (_cancelledBen &&
            active.length == 1 &&
            _isAna(active.single.patientName)) {
          _viewedOnlyAna = true;
          _append('Verified: only Ana remains active.');
        }
        _showMenu();
      case '3':
        _append('Enter patient name:');
        _inputMode = _ClinicInput.searchName;
      case '4':
        _append('Enter Appointment ID:');
        _inputMode = _ClinicInput.appointmentId;
      case '5':
        _append('Goodbye!');
        _inputMode = _ClinicInput.none;
        _hasExited = true;
        final remaining = _appointments
            .where((appointment) => appointment.active)
            .toList();
        _testPassed =
            _viewedBothAppointments &&
            _searchedAna &&
            _cancelledBen &&
            _viewedOnlyAna &&
            remaining.length == 1 &&
            _isAna(remaining.single.patientName);
        _append(
          _testPassed
              ? 'Test result: Book, View, Search and Cancel all work. Ben’s appointment is cancelled, so the list shows only Ana.'
              : 'Test incomplete. Run the program and try again.',
        );
      default:
        _append('Invalid choice!');
        _showMenu();
    }
  }

  void _handleBookingDetail(String input) {
    if (_inputMode == _ClinicInput.patientName && input.isEmpty) {
      _append('Enter a patient name.');
      _append(_bookingPrompts.first);
      return;
    }
    if (_inputMode == _ClinicInput.age) {
      final age = int.tryParse(input);
      if (age == null || age < 0) {
        _append('Enter a valid age.');
        _append(_bookingPrompts[_draftDetails.length]);
        return;
      }
    }
    _draftDetails.add(input);
    if (_draftDetails.length < _bookingPrompts.length) {
      _append(_bookingPrompts[_draftDetails.length]);
      _inputMode = _bookingInputAt(_draftDetails.length);
      return;
    }

    final appointment = _ClinicAppointment(
      id: _appointments.length + 1,
      patientName: _draftDetails[0],
      age: int.parse(_draftDetails[1]),
      doctor: _draftDetails[2],
      date: _draftDetails[3],
      time: _draftDetails[4],
      reason: _draftDetails[5],
    );
    _appointments.add(appointment);
    _viewedOnlyAna = false;
    _append('Appointment booked! ID ${appointment.id}');
    _showMenu();
  }

  _ClinicInput _bookingInputAt(int index) => switch (index) {
    0 => _ClinicInput.patientName,
    1 => _ClinicInput.age,
    2 => _ClinicInput.doctor,
    3 => _ClinicInput.date,
    4 => _ClinicInput.time,
    5 => _ClinicInput.reason,
    _ => _ClinicInput.none,
  };

  void _handleSearch(String input) {
    final matches = _appointments
        .where(
          (appointment) =>
              appointment.active && appointment.patientName.contains(input),
        )
        .toList();
    if (matches.isEmpty) {
      _append('No appointment found.');
    } else {
      for (final appointment in matches) {
        _append('ID ${appointment.id}: ${appointment.patientName}');
      }
    }
    if (matches.any((appointment) => _isAna(appointment.patientName))) {
      _searchedAna = true;
    }
    _showMenu();
  }

  void _handleCancel(String input) {
    final id = int.tryParse(input);
    if (id == null) {
      _append('Enter a valid appointment ID.');
      _append('Enter Appointment ID:');
      return;
    }
    final matches = _appointments.where((appointment) => appointment.id == id);
    if (matches.isEmpty) {
      _append('Appointment not found.');
    } else {
      final appointment = matches.first;
      if (appointment.active && _isBen(appointment.patientName)) {
        _cancelledBen = true;
      }
      appointment.active = false;
      _viewedOnlyAna = false;
      _append('Appointment cancelled.');
    }
    _showMenu();
  }

  @override
  Widget build(BuildContext context) {
    final inputEnabled =
        _activeTab == FinalTestFrame.terminalTab &&
        _inputMode != _ClinicInput.none &&
        !_hasExited;
    return FinalTestFrame(
      levelLabel: 'LEVEL 3 · FINAL TEST',
      title: 'Clinic Appointment System',
      level: 3,
      onBack: widget.onExit,
      runKey: const ValueKey('clinic-final-test-run'),
      onRun: _runProgram,
      files: _files,
      activeTab: _activeTab,
      onTabSelected: (tab) => setState(() => _activeTab = tab),
      lines: _terminalLines,
      emptyMessage: 'Run main.c to begin the appointment test.',
      terminalScrollController: _terminalScrollController,
      inputController: _inputController,
      inputKey: const ValueKey('clinic-final-test-input'),
      enterKey: const ValueKey('clinic-final-test-enter'),
      inputEnabled: inputEnabled,
      inputHint: !_hasRun
          ? 'Run the program to begin'
          : _hasExited
          ? 'Program finished'
          : switch (_inputMode) {
              _ClinicInput.choice => 'Type a menu choice (1-5)',
              _ClinicInput.patientName => 'Type patient name',
              _ClinicInput.age => 'Type patient age',
              _ClinicInput.doctor => 'Type doctor name',
              _ClinicInput.date => 'Type appointment date',
              _ClinicInput.time => 'Type appointment time',
              _ClinicInput.reason => 'Type appointment reason',
              _ClinicInput.searchName => 'Type a patient name',
              _ClinicInput.appointmentId => 'Type appointment ID',
              _ClinicInput.none => '',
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
          (
            'Book Ana and Ben (choice 1)',
            _appointments.any((a) => _isAna(a.patientName)) &&
                _appointments.any((a) => _isBen(a.patientName)),
          ),
          ('View both bookings (choice 2)', _viewedBothAppointments),
          ('Search for Ana (choice 3)', _searchedAna),
          ('Cancel Ben (choice 4)', _cancelledBen),
          ('View again: only Ana is left', _viewedOnlyAna),
          ('Exit with choice 5', _hasExited && _testPassed),
        ],
        passed: _testPassed,
        continueKey: const ValueKey('clinic-final-test-continue'),
        onContinue: widget.onComplete,
      ),
    );
  }
}

enum _ClinicInput {
  none,
  choice,
  patientName,
  age,
  doctor,
  date,
  time,
  reason,
  searchName,
  appointmentId,
}

class _ClinicAppointment {
  _ClinicAppointment({
    required this.id,
    required this.patientName,
    required this.age,
    required this.doctor,
    required this.date,
    required this.time,
    required this.reason,
  });

  final int id;
  final String patientName;
  final int age;
  final String doctor;
  final String date;
  final String time;
  final String reason;
  bool active = true;
}
