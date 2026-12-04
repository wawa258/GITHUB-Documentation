#ifndef INVENTORY_FUNCTIONS_H
#define INVENTORY_FUNCTIONS_H

#define MAX_ITEMS 100
// warn when stock drops below 5
#define LOW_STOCK 5

struct Item {
    char name[50];
    int quantity;
    float price;
};

void addItem();
void viewItems();
void updateStock();
void lowStockAlert();

#endif
