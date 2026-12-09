import 'package:flutter/material.dart';

import 'final_test_frame.dart';

class LevelFiveFinalTestScreen extends StatefulWidget {
  const LevelFiveFinalTestScreen({
    super.key,
    required this.onExit,
    required this.onComplete,
  });

  final VoidCallback onExit;
  final VoidCallback onComplete;

  @override
  State<LevelFiveFinalTestScreen> createState() =>
      _LevelFiveFinalTestScreenState();
}

class _LevelFiveFinalTestScreenState extends State<LevelFiveFinalTestScreen> {
  static const _files = <String, String>{
    'main.c': r'''#include <stdio.h>
#include "library_functions.h"

int main() {
    int choice;

    do {
        printf("\n1. Add Book\n2. View Books\n3. Borrow\n4. Return\n5. Exit\n");
        printf("Choice: ");
        scanf("%d", &choice);
        getchar();

        switch (choice) {
            case 1: addBook(); break;
            case 2: viewBooks(); break;
            case 3: borrowBook(); break;
            case 4: returnBook(); break;
            case 5: printf("Goodbye!\n"); break;
            default: printf("Invalid choice!\n");
        }
    } while (choice != 5);

    return 0;
}''',
    'library_functions.h': r'''#ifndef LIBRARY_FUNCTIONS_H
#define LIBRARY_FUNCTIONS_H

#define AVAILABLE 0
#define BORROWED 1

struct Book {
    int id;
    char title[50];
    char author[50];
    int status;
};

void addBook();
void viewBooks();
void borrowBook();
void returnBook();

#endif''',
    'library_functions.c': r'''#include <stdio.h>
#include "library_functions.h"

#define MAX_BOOKS 100

struct Book books[MAX_BOOKS];
int bookCount = 0;

void addBook() {
    struct Book b;
    b.id = bookCount + 1;
    b.status = AVAILABLE;
    printf("Title: ");
    fgets(b.title, sizeof(b.title), stdin);
    printf("Author: ");
    fgets(b.author, sizeof(b.author), stdin);
    books[bookCount] = b;
    bookCount++;
}

void viewBooks() {
    for (int i = 0; i < bookCount; i++) {
        printf("%d. %s - %s\n", books[i].id, books[i].title,
               books[i].status == AVAILABLE ? "Available" : "Borrowed");
    }
}

void borrowBook() {
    int id;
    printf("Book ID: ");
    scanf("%d", &id);
    for (int i = 0; i < bookCount; i++) {
        if (books[i].id == id) {
            if (books[i].status == AVAILABLE) {
                books[i].status = BORROWED;
                printf("Book borrowed\n");
            } else {
                printf("Book is not available\n");
            }
            return;
        }
    }
    printf("Book not found.\n");
}

void returnBook() {
    int id;
    printf("Book ID: ");
    scanf("%d", &id);
    for (int i = 0; i < bookCount; i++) {
        if (books[i].id == id) {
            books[i].status = AVAILABLE;
            printf("Book returned\n");
            return;
        }
    }
    printf("Book not found.\n");
}''',
  };

  final TextEditingController _inputController = TextEditingController();
  final ScrollController _terminalScrollController = ScrollController();
  final List<FinalTestLine> _terminalLines = [];
  String _activeTab = FinalTestFrame.terminalTab;
  _LibraryInput _inputMode = _LibraryInput.none;
  String _draftTitle = '';
  bool _added = false;
  bool _viewed = false;
  bool _borrowedOnce = false;
  bool _secondBorrowRejected = false;
  bool _returned = false;
  bool _bookAvailable = true;
  bool _hasRun = false;
  bool _hasExited = false;

  bool get _testPassed =>
      _added &&
      _viewed &&
      _borrowedOnce &&
      _secondBorrowRejected &&
      _returned &&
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
    _append('1. Add Book');
    _append('2. View Books');
    _append('3. Borrow');
    _append('4. Return');
    _append('5. Exit');
    _append('Choice:');
    _inputMode = _LibraryInput.choice;
  }

  void _runProgram() {
    setState(() {
      _terminalLines.clear();
      _inputController.clear();
      _draftTitle = '';
      _added = false;
      _viewed = false;
      _borrowedOnce = false;
      _secondBorrowRejected = false;
      _returned = false;
      _bookAvailable = true;
      _hasRun = true;
      _hasExited = false;
      _inputMode = _LibraryInput.none;
      _append('> run', input: true);
      _showMenu();
    });
  }

  void _submitInput(String value) {
    if (!_hasRun || _inputMode == _LibraryInput.none) return;
    final text = value.trim();
    if (text.isEmpty) return;

    setState(() {
      _append(text, input: true);

      switch (_inputMode) {
        case _LibraryInput.choice:
          switch (text) {
            case '1':
              _append('Title:');
              _inputMode = _LibraryInput.title;
            case '2':
              _viewed = true;
              _append(
                _added
                    ? '1. $_draftTitle - ${_bookAvailable ? 'Available' : 'Borrowed'}'
                    : 'No books.',
              );
              _showMenu();
            case '3':
              _append('Book ID:');
              _inputMode = _LibraryInput.borrowId;
            case '4':
              _append('Book ID:');
              _inputMode = _LibraryInput.returnId;
            case '5':
              _append('Goodbye!');
              _hasExited = true;
              _inputMode = _LibraryInput.none;
            default:
              _append('Invalid choice!');
              _showMenu();
          }
        case _LibraryInput.title:
          _draftTitle = text;
          _append('Author:');
          _inputMode = _LibraryInput.author;
        case _LibraryInput.author:
          _added = true;
          _append('Book added');
          _showMenu();
          _inputMode = _LibraryInput.choice;
        case _LibraryInput.borrowId:
          if (_added && text == '1') {
            if (_bookAvailable) {
              _borrowedOnce = true;
              _bookAvailable = false;
              _append('Book borrowed');
            } else {
              _secondBorrowRejected = true;
              _append('Book is not available');
            }
          } else {
            _append('Book not found.');
          }
          _showMenu();
        case _LibraryInput.returnId:
          if (_added && text == '1') {
            _returned = true;
            _bookAvailable = true;
            _append('Book returned');
          } else {
            _append('Book not found.');
          }
          _showMenu();
        case _LibraryInput.none:
          break;
      }
      _inputController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final canContinue = _testPassed;
    final checklist = FinalTestChecklist(
      description: _hasExited
          ? _testPassed
                ? 'Test result: Add Book, View Books, Borrow and Return all work. The second student is told the book is not available, and after the return the book is back on the shelf.'
                : 'Test incomplete. Run the program and try again.'
          : 'Run the menu and test the full borrow and return cycle.',
      items: [
        ('Add a book', _added),
        ('View the book list', _viewed),
        ('Borrow once', _borrowedOnce),
        ('Reject a second borrow', _secondBorrowRejected),
        ('Return the book', _returned),
        ('Exit the menu', _hasExited),
      ],
      passed: _testPassed,
      continueKey: const ValueKey('library-final-test-continue'),
      onContinue: widget.onComplete,
    );

    return FinalTestFrame(
      levelLabel: 'TASK 6',
      title: 'LIBRARY SYSTEM TEST',
      level: 5,
      onBack: widget.onExit,
      runKey: const ValueKey('library-final-test-run'),
      onRun: _runProgram,
      files: _files,
      activeTab: _activeTab,
      onTabSelected: (tab) => setState(() => _activeTab = tab),
      lines: _terminalLines,
      emptyMessage: 'Run the library program to start testing.',
      terminalScrollController: _terminalScrollController,
      inputController: _inputController,
      inputKey: const ValueKey('library-final-test-input'),
      enterKey: const ValueKey('library-final-test-enter'),
      inputEnabled: _hasRun && _inputMode != _LibraryInput.none,
      inputHint: switch (_inputMode) {
        _LibraryInput.choice => 'Enter 1-5',
        _LibraryInput.title => 'Enter a title',
        _LibraryInput.author => 'Enter an author',
        _LibraryInput.borrowId => 'Enter the book ID',
        _LibraryInput.returnId => 'Enter the book ID',
        _LibraryInput.none => 'Run the program',
      },
      onSubmit: _submitInput,
      hasRun: _hasRun,
      finished: _hasExited,
      checklist: canContinue || _hasExited ? checklist : null,
    );
  }
}

enum _LibraryInput { none, choice, title, author, borrowId, returnId }
