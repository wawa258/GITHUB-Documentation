import 'package:flutter/material.dart';

import 'final_test_frame.dart';

class LevelSixFinalTestScreen extends StatefulWidget {
  const LevelSixFinalTestScreen({
    super.key,
    required this.onExit,
    required this.onComplete,
  });

  final VoidCallback onExit;
  final VoidCallback onComplete;

  @override
  State<LevelSixFinalTestScreen> createState() =>
      _LevelSixFinalTestScreenState();
}

class _LevelSixFinalTestScreenState extends State<LevelSixFinalTestScreen> {
  static const _files = <String, String>{
    'main.c': r'''#include <stdio.h>
#include "water_functions.h"

int main() {
    int choice;
    do {
        printf("\n1. Add Customer\n2. Compute Bill\n3. View Bills\n4. Exit\n");
        printf("Choice: ");
        scanf("%d", &choice);
        getchar();

        switch (choice) {
            case 1: addCustomer(); break;
            case 2: computeBill(); break;
            case 3: viewBills(); break;
            case 4: printf("Goodbye\n"); break;
            default: printf("Invalid choice!\n");
        }
    } while (choice != 4);
    return 0;
}''',
    'water_functions.h': r'''#ifndef WATER_FUNCTIONS_H
#define WATER_FUNCTIONS_H

#define RATE_LOW 15.0
#define RATE_MID 20.0
#define RATE_HIGH 30.0

struct Customer {
    char name[50];
    float previous;
    float current;
    float usage;
    float bill;
};

void addCustomer();
void computeBill();
void viewBills();

#endif''',
    'water_functions.c': r'''#include <stdio.h>
#include "water_functions.h"

struct Customer customers[100];
int customerCount = 0;

void addCustomer() {
    struct Customer c;
    printf("Name: ");
    fgets(c.name, sizeof(c.name), stdin);
    printf("Previous reading: ");
    scanf("%f", &c.previous);
    printf("Current reading: ");
    scanf("%f", &c.current);
    c.usage = c.current - c.previous;
    c.bill = 0;
    customers[customerCount++] = c;
}

void computeBill() {
    for (int i = 0; i < customerCount; i++) {
        float u = customers[i].usage;
        if (u > 10 && u <= 20)
            customers[i].bill = u * RATE_MID;
        else if (u > 20)
            customers[i].bill = u * RATE_HIGH;
        else
            customers[i].bill = u * RATE_LOW;
    }
}

void viewBills() {
    for (int i = 0; i < customerCount; i++)
        printf("%s: %.2f\n", customers[i].name, customers[i].bill);
}''',
  };

  final TextEditingController _inputController = TextEditingController();
  final ScrollController _terminalScrollController = ScrollController();
  final List<FinalTestLine> _terminalLines = [];
  String _activeTab = FinalTestFrame.terminalTab;
  _WaterInput _inputMode = _WaterInput.none;
  final List<_WaterCustomer> _customers = [];
  String _draftName = '';
  bool _viewedCorrectBills = false;
  bool _hasRun = false;
  bool _hasExited = false;

  /// The customers to test, with the units each one used: one for every
  /// price.
  static const _wanted = [('Rosa', 8.0), ('Pedro', 18.0), ('Lito', 25.0)];

  static bool _named(String name, String first) =>
      name.toLowerCase().split(RegExp(r'\s+')).contains(first.toLowerCase());

  /// The customer called [name] with the right units. One typed in with a
  /// wrong reading can simply be added again.
  _WaterCustomer? _added((String, double) wanted) => _customers
      .where(
        (customer) =>
            _named(customer.name, wanted.$1) &&
            (customer.usage - wanted.$2).abs() < 0.001,
      )
      .firstOrNull;

  bool get _allAdded => _wanted.every((wanted) => _added(wanted) != null);

  bool get _computed =>
      _allAdded && _wanted.every((wanted) => _added(wanted)!.bill != null);

  bool get _testPassed => _computed && _viewedCorrectBills && _hasExited;

  static String _short(double value) => value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(3);

  FinalTestGuide? get _guide {
    final missing = _wanted
        .where((wanted) => _added(wanted) == null)
        .firstOrNull;
    switch (_inputMode) {
      case _WaterInput.choice:
        if (missing != null) {
          return FinalTestGuide(
            '1',
            'Choice 1 adds a customer. Add ${missing.$1}, who used '
                '${_short(missing.$2)} units.',
          );
        }
        if (!_computed) {
          return const FinalTestGuide(
            '2',
            'Choice 2 computes the bill of every customer.',
          );
        }
        if (!_viewedCorrectBills) {
          return const FinalTestGuide(
            '3',
            'Choice 3 shows the bills: Rosa 120, Pedro 360 and Lito 750.',
          );
        }
        return const FinalTestGuide(
          '4',
          'Everything works! Choice 4 closes the program and ends the test.',
        );
      case _WaterInput.name:
        return FinalTestGuide(
          missing?.$1 ?? 'Carla',
          'This is the customer\u2019s name.',
        );
      case _WaterInput.previous:
        return const FinalTestGuide(
          '100',
          'The number on the water meter last month.',
        );
      case _WaterInput.current:
        final wanted = _wanted
            .where((wanted) => _named(_draftName, wanted.$1))
            .firstOrNull;
        final units = wanted?.$2 ?? 10;
        return FinalTestGuide(
          _short(_draftPrevious + units),
          'The number this month: ${_short(_draftPrevious)} + '
              '${_short(units)} units used.',
        );
      case _WaterInput.none:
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
    _append('1. Add Customer');
    _append('2. Compute Bill');
    _append('3. View Bills');
    _append('4. Exit');
    _append('Choice:');
    _inputMode = _WaterInput.choice;
  }

  void _runProgram() {
    setState(() {
      _terminalLines.clear();
      _inputController.clear();
      _customers.clear();
      _draftName = '';
      _viewedCorrectBills = false;
      _hasRun = true;
      _hasExited = false;
      _append('> run', input: true);
      _showMenu();
    });
  }

  void _submitInput(String value) {
    if (!_hasRun || _inputMode == _WaterInput.none) return;
    final text = value.trim();
    if (text.isEmpty) return;

    setState(() {
      _append(text, input: true);
      _inputController.clear();
      switch (_inputMode) {
        case _WaterInput.choice:
          switch (text) {
            case '1':
              _append('Name:');
              _inputMode = _WaterInput.name;
            case '2':
              for (final customer in _customers) {
                customer.bill = _bill(customer.usage);
              }
              _append('Bills computed');
              _showMenu();
            case '3':
              if (_customers.isEmpty) _append('No customers yet.');
              for (final customer in _customers) {
                final bill = customer.bill ?? 0;
                _append('${customer.name}: ${bill.toStringAsFixed(2)}');
              }
              if (_computed) _viewedCorrectBills = true;
              _showMenu();
            case '4':
              _append('Goodbye');
              _hasExited = true;
              _inputMode = _WaterInput.none;
            default:
              _append('Invalid choice!');
              _showMenu();
          }
        case _WaterInput.name:
          _draftName = text;
          _append('Previous reading:');
          _inputMode = _WaterInput.previous;
        case _WaterInput.previous:
          final previous = double.tryParse(text);
          if (previous == null) {
            _append('Enter a valid previous reading:');
            return;
          }
          _draftPrevious = previous;
          _append('Current reading:');
          _inputMode = _WaterInput.current;
        case _WaterInput.current:
          final current = double.tryParse(text);
          if (current == null) {
            _append('Enter a valid current reading:');
            return;
          }
          _customers.add(
            _WaterCustomer(name: _draftName, usage: current - _draftPrevious),
          );
          _draftName = '';
          _draftPrevious = 0;
          _showMenu();
        case _WaterInput.none:
          break;
      }
    });
  }

  double _draftPrevious = 0;

  static double _bill(double usage) {
    if (usage > 10 && usage <= 20) return usage * 20;
    if (usage > 20) return usage * 30;
    return usage * 15;
  }

  @override
  Widget build(BuildContext context) {
    final checklist = FinalTestChecklist(
      description: _hasExited
          ? _testPassed
                ? 'Test result: Add Customer, Compute Bill and View Bills all work. Rosa pays the low rate, Pedro the medium rate, and Lito’s 25 units now get the highest rate.'
                : 'Test incomplete. Add Rosa, Pedro and Lito with the required usage, then compute, view and exit.'
          : 'Follow the yellow box: it always shows the next step, even after a '
                'mistake.',
      guide: _guide,
      items: [
        for (final wanted in _wanted)
          (
            'Add ${wanted.$1}: ${_short(wanted.$2)} units (choice 1)',
            _added(wanted) != null,
          ),
        ('Compute the bills (choice 2)', _computed),
        ('View the bills (choice 3)', _viewedCorrectBills),
        ('Exit with choice 4', _hasExited),
      ],
      passed: _testPassed,
      continueKey: const ValueKey('water-final-test-continue'),
      onContinue: widget.onComplete,
    );

    return FinalTestFrame(
      levelLabel: 'LEVEL 6 · FINAL TEST',
      title: 'Water Bill System',
      level: 6,
      onBack: widget.onExit,
      runKey: const ValueKey('water-final-test-run'),
      onRun: _runProgram,
      files: _files,
      activeTab: _activeTab,
      onTabSelected: (tab) => setState(() => _activeTab = tab),
      lines: _terminalLines,
      emptyMessage: 'Run main.c to begin the water bill test.',
      terminalScrollController: _terminalScrollController,
      inputController: _inputController,
      inputKey: const ValueKey('water-final-test-input'),
      enterKey: const ValueKey('water-final-test-enter'),
      inputEnabled:
          _activeTab == FinalTestFrame.terminalTab &&
          _inputMode != _WaterInput.none &&
          !_hasExited,
      inputHint: !_hasRun
          ? 'Run the program to begin'
          : _hasExited
          ? 'Program finished'
          : switch (_inputMode) {
              _WaterInput.choice => 'Type a menu choice (1-4)',
              _WaterInput.name => 'Type a customer name',
              _WaterInput.previous => 'Type the previous reading',
              _WaterInput.current => 'Type the current reading',
              _WaterInput.none => '',
            },
      onSubmit: _submitInput,
      hasRun: _hasRun,
      finished: _hasExited,
      checklist: checklist,
    );
  }
}

enum _WaterInput { none, choice, name, previous, current }

class _WaterCustomer {
  _WaterCustomer({required this.name, required this.usage});

  final String name;
  final double usage;

  /// Null until the bills are computed.
  double? bill;
}
