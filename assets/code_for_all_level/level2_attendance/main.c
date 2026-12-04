#include <stdio.h>
#include "attendance_functions.h"

int main() {
    int choice;

    do {
        printf("\n1. Add Student\n2. Mark Attendance\n3. View Report\n4. Exit\n");
        printf("Choice: ");
        scanf("%d", &choice);
        getchar();

        switch (choice) {
            case 1: addStudent(); break;
            case 2: markAttendance(); break;
            case 3: viewReport(); break;
            case 4: printf("Goodbye!\n"); break;
            default: printf("Invalid choice!\n");
        }
    } while (choice != 4);

    return 0;
}
