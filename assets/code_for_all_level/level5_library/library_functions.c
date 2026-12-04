#include <stdio.h>
#include <string.h>
#include "library_functions.h"

#define MAX_BOOKS 100

struct Book books[MAX_BOOKS];
int bookCount = 0;

void addBook() {
    if (bookCount >= MAX_BOOKS) {          // extra safety check
        printf("Library is full.\n");
        return;
    }
    struct Book b;
    b.id = bookCount + 1;
    b.status = AVAILABLE;

    printf("Title: ");
    fgets(b.title, sizeof(b.title), stdin);
    b.title[strcspn(b.title, "\n")] = '\0';

    printf("Author: ");
    fgets(b.author, sizeof(b.author), stdin);
    b.author[strcspn(b.author, "\n")] = '\0';

    books[bookCount] = b;
    bookCount++;
}

void viewBooks() {
    for (int i = 0; i < bookCount; i++) {
        printf("%d. %s - ", books[i].id, books[i].title);
        if (books[i].status == AVAILABLE)
            printf("Available\n");
        else
            printf("Borrowed\n");
    }
}

void borrowBook() {
    int id;
    printf("Book ID: ");
    scanf("%d", &id);
    getchar();

    for (int i = 0; i < bookCount; i++) {
        if (books[i].id == id) {
            if (books[i].status == AVAILABLE) {
                books[i].status = BORROWED;
                printf("Book borrowed!\n");
            } else {
                printf("Book is not available.\n");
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
    getchar();
    for (int i = 0; i < bookCount; i++) {
        if (books[i].id == id) {
            books[i].status = AVAILABLE;
            printf("Book returned!\n");
            return;
        }
    }
    printf("Book not found.\n");
}
