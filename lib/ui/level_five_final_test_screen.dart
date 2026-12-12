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
  final List<_LibraryBook> _books = [];
  bool _viewed = false;
  bool _borrowedOnce = false;
  bool _secondBorrowRejected = false;
  bool _returnedOnce = false;
  bool _hasRun = false;
  bool _hasExited = false;

  bool get _added => _books.isNotEmpty;

  /// The ID of a book that is out right now, or null.
  int? get _borrowedId {
    final index = _books.indexWhere((book) => !book.available);
    return index < 0 ? null : index + 1;
  }

  /// A borrowed book came back and no book is out anymore.
  bool get _returned => _returnedOnce && _borrowedId == null;

  _LibraryBook? _bookWithId(String text) {
    final id = int.tryParse(text);
    return id == null || id < 1 || id > _books.length ? null : _books[id - 1];
  }

  FinalTestGuide? get _guide {
    final borrowed = _borrowedId;
    switch (_inputMode) {
      case _LibraryInput.choice:
        if (!_added) {
          return const FinalTestGuide('1', 'Choice 1 adds a book.');
        }
        if (!_viewed) {
          return const FinalTestGuide(
            '2',
            'Choice 2 shows the books. Yours must be on the list.',
          );
        }
        if (!_secondBorrowRejected) {
          return borrowed == null
              ? const FinalTestGuide('3', 'Choice 3 borrows a book.')
              : const FinalTestGuide(
                  '3',
                  'Try to borrow the same book again. The program must say no.',
                );
        }
        if (!_returned) {
          return const FinalTestGuide(
            '4',
            'Choice 4 returns the borrowed book.',
          );
        }
        return const FinalTestGuide(
          '5',
          'Everything works! Choice 5 closes the program and ends the test.',
        );
      case _LibraryInput.title:
        return const FinalTestGuide(
          'C Basics',
          'The title of the book. You can also type your own.',
        );
      case _LibraryInput.author:
        return const FinalTestGuide(
          'Mrs. Garcia',
          'Who wrote the book. You can also type your own.',
        );
      case _LibraryInput.borrowId:
        return borrowed == null
            ? const FinalTestGuide('1', 'The ID of your first book is 1.')
            : FinalTestGuide(
                '$borrowed',
                'Book $borrowed is already out, so this must be refused.',
              );
      case _LibraryInput.returnId:
        return borrowed == null
            ? const FinalTestGuide(
                '0',
                'No book is out yet. 0 goes back to the menu.',
              )
            : FinalTestGuide('$borrowed', 'Book $borrowed is the one to return.');
      case _LibraryInput.none:
        return null;
    }
  }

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
      _books.clear();
      _viewed = false;
      _borrowedOnce = false;
      _secondBorrowRejected = false;
      _returnedOnce = false;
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
              if (_added) {
                _viewed = true;
              } else {
                _append('No books.');
              }
              for (final (index, book) in _books.indexed) {
                _append(
                  '${index + 1}. ${book.title} - '
                  '${book.available ? 'Available' : 'Borrowed'}',
                );
              }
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
          _books.add(_LibraryBook(_draftTitle));
          _append('Book added');
          _showMenu();
        case _LibraryInput.borrowId:
          if (_bookWithId(text) case final book?) {
            if (book.available) {
              _borrowedOnce = true;
              book.available = false;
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
          if (_bookWithId(text) case final book?) {
            if (!book.available) _returnedOnce = true;
            book.available = true;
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
    final checklist = FinalTestChecklist(
      description: _hasExited
          ? _testPassed
                ? 'Test result: Add Book, View Books, Borrow and Return all work. The second student is told the book is not available, and after the return the book is back on the shelf.'
                : 'Test incomplete. Run the program and try again.'
          : 'Follow the yellow box: it always shows the next step, even after a '
            'mistake.',
      guide: _guide,
      items: [
        ('Add a book (choice 1)', _added),
        ('View the book list (choice 2)', _viewed),
        ('Borrow the book (choice 3)', _borrowedOnce),
        ('Borrow it again: refused', _secondBorrowRejected),
        ('Return the book (choice 4)', _returned),
        ('Exit with choice 5', _hasExited),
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
      inputEnabled:
          _activeTab == FinalTestFrame.terminalTab &&
          _hasRun &&
          _inputMode != _LibraryInput.none,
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
      checklist: checklist,
    );
  }
}

enum _LibraryInput { none, choice, title, author, borrowId, returnId }

class _LibraryBook {
  _LibraryBook(this.title);

  final String title;
  bool available = true;
}
