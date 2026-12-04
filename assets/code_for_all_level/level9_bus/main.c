#include <stdio.h>
#include "bus_functions.h"

int main() {
    int choice;

    do {
        printf("\n1. Show Seats\n2. Reserve Seat\n3. Cancel Seat\n4. Exit\n");
        printf("Choice: ");
        scanf("%d", &choice);
        getchar();

        switch (choice) {
            case 1: showSeats(); break;
            case 2: reserveSeat(); break;
            case 3: cancelSeat(); break;
            case 4: printf("Goodbye!\n"); break;
            default: printf("Invalid choice!\n");
        }
    } while (choice != 4);

    return 0;
}
