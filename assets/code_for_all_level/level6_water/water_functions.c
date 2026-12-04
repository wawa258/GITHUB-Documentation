#include <stdio.h>
#include <string.h>
#include "water_functions.h"

#define MAX_CUSTOMERS 100

struct Customer customers[MAX_CUSTOMERS];
int customerCount = 0;

void addCustomer() {
    if (customerCount >= MAX_CUSTOMERS) {  // extra safety check
        printf("Customer list is full.\n");
        return;
    }
    struct Customer c;
    printf("Name: ");
    fgets(c.name, sizeof(c.name), stdin);
    c.name[strcspn(c.name, "\n")] = '\0';

    printf("Previous reading: ");
    scanf("%f", &c.previous);
    printf("Current reading: ");
    scanf("%f", &c.current);
    getchar();

    c.usage = c.current - c.previous;
    c.bill = 0;
    customers[customerCount++] = c;
}

void computeBill() {
    for (int i = 0; i < customerCount; i++) {
        float u = customers[i].usage;
        if (u > 10 && u <= 20)
            customers[i].bill = u * RATE_MID;
        else if (u > 20)
            customers[i].bill = u * RATE_HIGH;
        else
            customers[i].bill = u * RATE_LOW;
    }
}

void viewBills() {
    for (int i = 0; i < customerCount; i++) {
        printf("%s: %.2f\n", customers[i].name, customers[i].bill);
    }
}
