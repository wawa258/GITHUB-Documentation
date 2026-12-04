#include <stdio.h>
#include <string.h>
#include "inventory_functions.h"

struct Item items[MAX_ITEMS];
int itemCount = 0;

void addItem() {
    if (itemCount >= MAX_ITEMS) {          // extra safety check
        printf("Inventory is full.\n");
        return;
    }
    struct Item it;
    printf("Name: ");
    fgets(it.name, sizeof(it.name), stdin);
    it.name[strcspn(it.name, "\n")] = '\0';

    printf("Quantity: ");
    scanf("%d", &it.quantity);
    printf("Price: ");
    scanf("%f", &it.price);
    getchar();

    items[itemCount++] = it;
}

void viewItems() {
    for (int i = 0; i < itemCount; i++) {
        printf("%s: %d x %.2f = %.2f\n",
               items[i].name, items[i].quantity, items[i].price,
               items[i].quantity * items[i].price);
    }
}

void updateStock() {
    int id, change;
    printf("Item number: ");
    scanf("%d", &id);
    printf("Change (+ add, - sell): ");
    scanf("%d", &change);
    getchar();

    if (id < 1 || id > itemCount) {        // extra safety check
        printf("Item not found.\n");
        return;
    }
    if (items[id - 1].quantity + change < 0) {
        printf("Not enough stock.\n");
        return;
    }
    items[id - 1].quantity += change;
    printf("New quantity: %d\n", items[id - 1].quantity);
}

void lowStockAlert() {
    int found = 0;
    for (int i = 0; i < itemCount; i++) {
        if (items[i].quantity < LOW_STOCK) {
            printf("LOW: %s (%d left)\n", items[i].name, items[i].quantity);
            found = 1;
        }
    }
    if (!found)
        printf("All items are well stocked.\n");
}
