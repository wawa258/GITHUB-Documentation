#include <stdio.h>
#include "task_functions.h"

int main() {
    int choice;

    do {
        printf("\n=== TO-DO LIST ===\n1. Add Task\n2. View Tasks\n3. Complete Task\n4. Exit\n");
        printf("Choice: ");
        scanf("%d", &choice);
        getchar();

        switch (choice) {
            case 1: addTask(); break;
            case 2: viewTasks(); break;
            case 3: completeTask(); break;
            case 4: printf("Goodbye!\n"); break;
            default: printf("Invalid choice!\n");
        }
    } while (choice != 4);

    return 0;
}
