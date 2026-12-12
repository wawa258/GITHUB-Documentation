import 'package:flutter/material.dart';

import 'final_test_frame.dart';

class LevelSevenFinalTestScreen extends StatefulWidget {
  const LevelSevenFinalTestScreen({
    super.key,
    required this.onExit,
    required this.onComplete,
  });

  final VoidCallback onExit;
  final VoidCallback onComplete;

  @override
  State<LevelSevenFinalTestScreen> createState() =>
      _LevelSevenFinalTestScreenState();
}

class _LevelSevenFinalTestScreenState extends State<LevelSevenFinalTestScreen> {
  static const _files = <String, String>{
    'main.c': r'''#include <stdio.h>
#include "inventory_functions.h"

int main() {
    int choice;
    do {
        printf("\n1. Add Item\n2. View Items\n3. Update Stock\n4. Low-Stock Alert\n5. Exit\n");
        printf("Choice: ");
        scanf("%d", &choice);
        getchar();
        switch (choice) {
            case 1: addItem(); break;
            case 2: viewItems(); break;
            case 3: updateStock(); break;
            case 4: lowStockAlert(); break;
            case 5: printf("Goodbye!\n"); break;
            default: printf("Invalid choice!\n");
        }
    } while (choice != 5);
    return 0;
}''',
    'inventory_functions.h': r'''#ifndef INVENTORY_FUNCTIONS_H
#define INVENTORY_FUNCTIONS_H

#define MAX_ITEMS 100
#define LOW_STOCK 5

struct Item {
    char name[50];
    int quantity;
    float price;
};

void addItem();
void viewItems();
void updateStock();
void lowStockAlert();

#endif''',
    'inventory_functions.c': r'''#include <stdio.h>
#include <string.h>
#include "inventory_functions.h"

struct Item items[MAX_ITEMS];
int itemCount = 0;

void addItem() {
    struct Item it;
    printf("Name: ");
    fgets(it.name, sizeof(it.name), stdin);
    it.name[strcspn(it.name, "\n")] = '\0';
    printf("Quantity: ");
    scanf("%d", &it.quantity);
    printf("Price: ");
    scanf("%f", &it.price);
    getchar();
    items[itemCount++] = it;
}

void viewItems() {
    for (int i = 0; i < itemCount; i++)
        printf("%s: %d at %.2f\n", items[i].name, items[i].quantity, items[i].price);
}

void updateStock() {
    int id, change;
    printf("Item number: ");
    scanf("%d", &id);
    printf("Change (+ add, - sell): ");
    scanf("%d", &change);
    getchar();
    if (items[id - 1].quantity + change < 0) {
        printf("Not enough stock.\n");
        return;
    }
    items[id - 1].quantity += change;
    printf("New quantity: %d\n", items[id - 1].quantity);
}

void lowStockAlert() {
    int found = 0;
    for (int i = 0; i < itemCount; i++) {
        if (items[i].quantity < LOW_STOCK) {
            printf("LOW: %s (%d left)\n", items[i].name, items[i].quantity);
            found = 1;
        }
    }
    if (!found)
        printf("All items are well stocked.\n");
}''',
  };

  final TextEditingController _inputController = TextEditingController();
  final ScrollController _terminalScrollController = ScrollController();
  final List<FinalTestLine> _terminalLines = [];
  final List<_InventoryItem> _items = [];
  String _activeTab = FinalTestFrame.terminalTab;
  _InventoryInput _inputMode = _InventoryInput.none;
  String _draftName = '';
  int _draftQuantity = 0;
  double _draftPrice = 0;
  int _selectedItemId = 0;
  bool _soldSugar = false;
  bool _viewedItems = false;
  bool _rejectedOversell = false;
  bool _alertedLowStock = false;
  bool _hasRun = false;
  bool _hasExited = false;

  static bool _named(String name, String first) =>
      name.toLowerCase().split(RegExp(r'\s+')).contains(first);

  static bool _isSugar(_InventoryItem item) => _named(item.name, 'sugar');

  bool get _hasSoap => _items.any((item) => _named(item.name, 'soap'));

  /// The item number of the Sugar, or 0 while it isn't added.
  int get _sugarId => _items.indexWhere(_isSugar) + 1;

  /// How much Sugar to sell so that it runs low but doesn't run out.
  static int _saleFor(int quantity) => quantity > 3 ? quantity - 3 : 1;

  FinalTestGuide? get _guide {
    final sugar = _sugarId == 0 ? null : _items[_sugarId - 1];
    switch (_inputMode) {
      case _InventoryInput.choice:
        if (!_hasSoap || sugar == null) {
          return FinalTestGuide(
            '1',
            'Choice 1 adds an item. Add ${_hasSoap ? 'Sugar' : 'Soap'}.',
          );
        }
        if (!_viewedItems) {
          return const FinalTestGuide(
            '2',
            'Choice 2 shows the items. Soap and Sugar must be there.',
          );
        }
        if (!_soldSugar || (!_alertedLowStock && sugar.quantity >= 5)) {
          return const FinalTestGuide(
            '3',
            'Choice 3 changes the stock. Sell some Sugar.',
          );
        }
        if (!_rejectedOversell) {
          return const FinalTestGuide(
            '3',
            'Now try to sell more Sugar than you have. It must be refused.',
          );
        }
        if (!_alertedLowStock) {
          return const FinalTestGuide(
            '4',
            'Choice 4 lists items that are almost out. Sugar must be there.',
          );
        }
        return const FinalTestGuide(
          '5',
          'Everything works! Choice 5 closes the program and ends the test.',
        );
      case _InventoryInput.name:
        return FinalTestGuide(
          !_hasSoap
              ? 'Soap'
              : sugar == null
              ? 'Sugar'
              : 'Rice',
          'This is the name of the item.',
        );
      case _InventoryInput.quantity:
        return FinalTestGuide(
          _named(_draftName, 'sugar') ? '8' : '12',
          'How many $_draftName the store has.',
        );
      case _InventoryInput.price:
        return FinalTestGuide(
          _named(_draftName, 'sugar') ? '2.50' : '5.00',
          'The price of one $_draftName.',
        );
      case _InventoryInput.itemId:
        return sugar == null
            ? const FinalTestGuide(
                '0',
                'Sugar is not added yet. 0 goes back to the menu.',
              )
            : FinalTestGuide('$_sugarId', 'Sugar is item number $_sugarId.');
      case _InventoryInput.change:
        final item = _items[_selectedItemId - 1];
        if (!_isSugar(item)) {
          return FinalTestGuide(
            '0',
            'This is ${item.name}, not Sugar. 0 changes nothing.',
          );
        }
        if (item.quantity == 0 && !_soldSugar) {
          return const FinalTestGuide(
            '8',
            'The Sugar is all gone. Add 8 so there is some to sell.',
          );
        }
        if (!_soldSugar || (!_alertedLowStock && item.quantity >= 5)) {
          final sale = _saleFor(item.quantity);
          return FinalTestGuide(
            '-$sale',
            'A minus sells. ${item.quantity} - $sale leaves '
                '${item.quantity - sale}.',
          );
        }
        if (!_rejectedOversell) {
          return FinalTestGuide(
            '-${item.quantity + 6}',
            'There are only ${item.quantity} left, so this must be refused.',
          );
        }
        return const FinalTestGuide(
          '0',
          'The stock is already tested. 0 changes nothing.',
        );
      case _InventoryInput.none:
        return null;
    }
  }

  bool get _testPassed =>
      _hasSoap &&
      _sugarId > 0 &&
      _viewedItems &&
      _soldSugar &&
      _rejectedOversell &&
      _alertedLowStock &&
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
    _append('1. Add Item');
    _append('2. View Items');
    _append('3. Update Stock');
    _append('4. Low-Stock Alert');
    _append('5. Exit');
    _append('Choice:');
    _inputMode = _InventoryInput.choice;
  }

  void _runProgram() {
    setState(() {
      _terminalLines.clear();
      _inputController.clear();
      _items.clear();
      _draftName = '';
      _draftQuantity = 0;
      _draftPrice = 0;
      _selectedItemId = 0;
      _soldSugar = false;
      _viewedItems = false;
      _rejectedOversell = false;
      _alertedLowStock = false;
      _hasRun = true;
      _hasExited = false;
      _showMenu();
    });
  }

  void _submitInput(String value) {
    if (!_hasRun || _inputMode == _InventoryInput.none) return;
    final text = value.trim();
    if (text.isEmpty) return;

    setState(() {
      _append(text, input: true);
      _inputController.clear();

      switch (_inputMode) {
        case _InventoryInput.choice:
          switch (text) {
            case '1':
              _append('Name:');
              _inputMode = _InventoryInput.name;
            case '2':
              if (_hasSoap && _sugarId > 0) _viewedItems = true;
              if (_items.isEmpty) {
                _append('No items.');
              } else {
                for (var index = 0; index < _items.length; index++) {
                  final item = _items[index];
                  _append(
                    '${index + 1}. ${item.name}: ${item.quantity} at '
                    '${item.price.toStringAsFixed(2)}',
                  );
                }
              }
              _showMenu();
            case '3':
              _append('Item number:');
              _inputMode = _InventoryInput.itemId;
            case '4':
              var found = false;
              for (final item in _items) {
                if (item.quantity < 5) {
                  _append('LOW: ${item.name} (${item.quantity} left)');
                  if (_isSugar(item)) _alertedLowStock = true;
                  found = true;
                }
              }
              if (!found) _append('All items are well stocked.');
              _showMenu();
            case '5':
              _append('Goodbye!');
              _hasExited = true;
              _inputMode = _InventoryInput.none;
            default:
              _append('Invalid choice!');
              _showMenu();
          }
        case _InventoryInput.name:
          _draftName = text;
          _append('Quantity:');
          _inputMode = _InventoryInput.quantity;
        case _InventoryInput.quantity:
          final quantity = int.tryParse(text);
          if (quantity == null || quantity < 0) {
            _append('Enter a valid quantity:');
            return;
          }
          _draftQuantity = quantity;
          _append('Price:');
          _inputMode = _InventoryInput.price;
        case _InventoryInput.price:
          final price = double.tryParse(text);
          if (price == null || !price.isFinite || price < 0) {
            _append('Enter a valid price:');
            return;
          }
          _draftPrice = price;
          _items.add(
            _InventoryItem(
              name: _draftName,
              quantity: _draftQuantity,
              price: _draftPrice,
            ),
          );
          _append('Item added');
          _showMenu();
        case _InventoryInput.itemId:
          final id = int.tryParse(text);
          if (id == null || id < 1 || id > _items.length) {
            _append('Item not found.');
            _showMenu();
            return;
          }
          _selectedItemId = id;
          _append('Change (+ add, - sell):');
          _inputMode = _InventoryInput.change;
        case _InventoryInput.change:
          final change = int.tryParse(text);
          if (change == null) {
            _append('Enter a valid stock change:');
            return;
          }
          final item = _items[_selectedItemId - 1];
          final updatedQuantity = item.quantity + change;
          if (updatedQuantity < 0) {
            _rejectedOversell = true;
            _append('Not enough stock.');
          } else {
            item.quantity = updatedQuantity;
            if (_isSugar(item) && change < 0) _soldSugar = true;
            _append('New quantity: ${item.quantity}');
          }
          _showMenu();
        case _InventoryInput.none:
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final checklist = FinalTestChecklist(
      description: _hasExited
          ? _testPassed
                ? 'Test result: Add Item, View Items, Update Stock and Low-Stock Alert all work. The sale of 9 is refused, and Sugar shows up in the low-stock alert.'
                : 'Test incomplete. Add Soap and Sugar, view items, sell 5 Sugar, try to sell 9 more, run the low-stock alert, then exit.'
          : 'Follow the yellow box: it always shows the next step, even after a '
                'mistake.',
      guide: _guide,
      items: [
        ('Add Soap and Sugar (choice 1)', _hasSoap && _sugarId > 0),
        ('View the items (choice 2)', _viewedItems),
        ('Sell some Sugar (choice 3)', _soldSugar),
        ('Sell too much: refused (choice 3)', _rejectedOversell),
        ('See the Sugar alert (choice 4)', _alertedLowStock),
        ('Exit with choice 5', _hasExited),
      ],
      passed: _testPassed,
      continueKey: const ValueKey('inventory-final-test-continue'),
      onContinue: widget.onComplete,
    );

    return FinalTestFrame(
      levelLabel: 'LEVEL 7 · FINAL TEST',
      title: 'Inventory Management System',
      level: 7,
      onBack: widget.onExit,
      runKey: const ValueKey('inventory-final-test-run'),
      onRun: _runProgram,
      files: _files,
      activeTab: _activeTab,
      onTabSelected: (tab) => setState(() => _activeTab = tab),
      lines: _terminalLines,
      emptyMessage: 'Run main.c to begin the inventory test.',
      terminalScrollController: _terminalScrollController,
      inputController: _inputController,
      inputKey: const ValueKey('inventory-final-test-input'),
      enterKey: const ValueKey('inventory-final-test-enter'),
      inputEnabled:
          _activeTab == FinalTestFrame.terminalTab &&
          _inputMode != _InventoryInput.none &&
          !_hasExited,
      inputHint: !_hasRun
          ? 'Run the program to begin'
          : _hasExited
          ? 'Program finished'
          : switch (_inputMode) {
              _InventoryInput.choice => 'Type a menu choice (1-5)',
              _InventoryInput.name => 'Type an item name',
              _InventoryInput.quantity => 'Type a quantity',
              _InventoryInput.price => 'Type an item price',
              _InventoryInput.itemId => 'Type an item number',
              _InventoryInput.change => 'Type a positive or negative change',
              _InventoryInput.none => '',
            },
      onSubmit: _submitInput,
      hasRun: _hasRun,
      finished: _hasExited,
      checklist: checklist,
    );
  }
}

enum _InventoryInput { none, choice, name, quantity, price, itemId, change }

class _InventoryItem {
  _InventoryItem({
    required this.name,
    required this.quantity,
    required this.price,
  });

  final String name;
  int quantity;
  final double price;
}
