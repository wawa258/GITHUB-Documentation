#include <stdio.h>
#include "grade_functions.h"

int main() {
    int choice;

    do {
        printf("\n1. Add Grades\n2. View Grades\n3. Class Summary\n4. Exit\n");
        printf("Choice: ");
        scanf("%d", &choice);
        getchar();

        switch (choice) {
            case 1: addGrades(); break;
            case 2: viewGrades(); break;
            case 3: showSummary(); break;
            case 4: printf("Goodbye!\n"); break;
            default: printf("Invalid choice!\n");
        }
    } while (choice != 4);

    return 0;
}
