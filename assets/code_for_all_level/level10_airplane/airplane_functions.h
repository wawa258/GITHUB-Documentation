#ifndef AIRPLANE_FUNCTIONS_H
#define AIRPLANE_FUNCTIONS_H

#define ROWS 6
#define COLS 4
#define BUSINESS_PRICE 5000.0
// economy costs less than business: 2000
#define ECONOMY_PRICE 2000.0

struct Ticket {
    char name[50];
    int row;
    int col;
    char seatClass;
    float price;
};

void showSeatMap();
void bookTicket();
void cancelTicket();
void saveFlight();

#endif
