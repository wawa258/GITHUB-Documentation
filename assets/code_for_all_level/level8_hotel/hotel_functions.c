#include <stdio.h>
#include "hotel_functions.h"

// the hotel starts with 10 free rooms (room number, rate, occupied, nights)
struct Room rooms[MAX_ROOMS] = {
    {1, 1000, 0, 0}, {2, 1200, 0, 0}, {3, 1000, 0, 0}, {4, 1200, 0, 0},
    {5, 1500, 0, 0}, {6, 1500, 0, 0}, {7, 1000, 0, 0}, {8, 1200, 0, 0},
    {9, 2000, 0, 0}, {10, 2000, 0, 0}
};
int roomCount = MAX_ROOMS;

void viewRooms() {
    for (int i = 0; i < roomCount; i++) {
        printf("Room %d (%.0f/night): ", rooms[i].number, rooms[i].rate);
        if (rooms[i].occupied == 0)
            printf("Available\n");
        else
            printf("Occupied\n");
    }
}

void reserveRoom() {
    int num, nights;
    printf("Room number: ");
    scanf("%d", &num);
    printf("Nights: ");
    scanf("%d", &nights);
    getchar();

    if (num < 1 || num > roomCount || nights < 1) {   // extra safety check
        printf("Invalid room or nights.\n");
        return;
    }
    if (rooms[num - 1].occupied == 1) {
        printf("Room is occupied.\n");
        return;
    }
    rooms[num - 1].occupied = 1;
    rooms[num - 1].nights = nights;
    printf("Room reserved!\n");
}

void checkOut() {
    int num;
    printf("Room number: ");
    scanf("%d", &num);
    getchar();
    if (num < 1 || num > roomCount || rooms[num - 1].occupied == 0) {   // extra safety check
        printf("That room is not occupied.\n");
        return;
    }
    float bill = rooms[num - 1].nights * rooms[num - 1].rate;
    printf("Total bill: %.2f\n", bill);
    rooms[num - 1].occupied = 0;
    rooms[num - 1].nights = 0;
}
