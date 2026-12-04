#include <stdio.h>
#include "inventory_functions.h"

int main() {
    int choice;

    do {
        printf("\n1. Add Item\n2. View Items\n3. Update Stock\n4. Low-Stock Alert\n5. Exit\n");
        printf("Choice: ");
        scanf("%d", &choice);
        getchar();

        switch (choice) {
            case 1: addItem(); break;
            case 2: viewItems(); break;
            case 3: updateStock(); break;
            case 4: lowStockAlert(); break;
            case 5: printf("Goodbye!\n"); break;
            default: printf("Invalid choice!\n");
        }
    } while (choice != 5);

    return 0;
}
