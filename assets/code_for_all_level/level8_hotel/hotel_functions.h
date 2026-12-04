#ifndef HOTEL_FUNCTIONS_H
#define HOTEL_FUNCTIONS_H

#define MAX_ROOMS 10

struct Room {
    int number;
    float rate;
    int occupied; // 0 = free, 1 = occupied
    int nights;
};

void viewRooms();
void reserveRoom();
void checkOut();

#endif
