#include <stdio.h>
#include "hotel_functions.h"

int main() {
    int choice;

    do {
        printf("\n1. View Rooms\n2. Reserve Room\n3. Check Out\n4. Exit\n");
        printf("Choice: ");
        scanf("%d", &choice);
        getchar();

        switch (choice) {
            case 1: viewRooms(); break;
            case 2: reserveRoom(); break;
            case 3: checkOut(); break;
            case 4: printf("Goodbye!\n"); break;
            default: printf("Invalid choice!\n");
        }
    } while (choice != 4);

    return 0;
}
