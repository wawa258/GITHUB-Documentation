#ifndef WATER_FUNCTIONS_H
#define WATER_FUNCTIONS_H

#define RATE_LOW 15.0
#define RATE_MID 20.0
#define RATE_HIGH 30.0

struct Customer {
    char name[50];
    float previous;
    float current;
    float usage;
    float bill;
};

void addCustomer();
void computeBill();
void viewBills();

#endif
