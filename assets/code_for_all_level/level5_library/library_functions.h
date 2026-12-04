#ifndef LIBRARY_FUNCTIONS_H
#define LIBRARY_FUNCTIONS_H

// states count from 0: 0 is the first state, 1 is the second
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

#endif
