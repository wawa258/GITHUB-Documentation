#include <stdio.h>
#include "appointment_functions.h"

int main() {
    int choice;

    do {
        printf("\n1. Book\n2. View\n3. Search\n4. Cancel\n5. Exit\n");
        printf("Choice: ");
        scanf("%d", &choice);
        getchar();

        switch (choice) {
            case 1: bookAppointment(); break;
            case 2: viewAppointments(); break;
            case 3: searchAppointment(); break;
            case 4: cancelAppointment(); break;
            case 5: printf("Goodbye!\n"); break;
            default: printf("Invalid choice!\n");
        }
    } while (choice != 5);

    return 0;
}
