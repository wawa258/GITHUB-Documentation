#include <stdio.h>
#include "airplane_functions.h"

int main() {
    int choice;

    do {
        printf("\n1. Show Seat Map\n2. Book Ticket\n3. Cancel Ticket\n4. Save Flight\n5. Exit\n");
        printf("Choice: ");
        scanf("%d", &choice);
        getchar();

        switch (choice) {
            case 1: showSeatMap(); break;
            case 2: bookTicket(); break;
            case 3: cancelTicket(); break;
            case 4: saveFlight(); break;
            case 5: printf("Goodbye!\n"); break;
            default: printf("Invalid choice!\n");
        }
    } while (choice != 5);

    return 0;
}
