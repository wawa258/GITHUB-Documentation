#include <stdio.h>
#include "water_functions.h"

int main() {
    int choice;

    do {
        printf("\n1. Add Customer\n2. Compute Bill\n3. View Bills\n4. Exit\n");
        printf("Choice: ");
        scanf("%d", &choice);
        getchar();

        switch (choice) {
            case 1: addCustomer(); break;
            case 2: computeBill(); break;
            case 3: viewBills(); break;
            case 4: printf("Goodbye!\n"); break;
            default: printf("Invalid choice!\n");
        }
    } while (choice != 4);

    return 0;
}
