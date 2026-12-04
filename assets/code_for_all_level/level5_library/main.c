#include <stdio.h>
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
}
