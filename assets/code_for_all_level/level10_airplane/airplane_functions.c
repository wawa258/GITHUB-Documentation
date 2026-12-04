#include <stdio.h>
#include <string.h>
#include "airplane_functions.h"

int taken[ROWS][COLS];
struct Ticket tickets[ROWS * COLS];
int ticketCount = 0;

void showSeatMap() {
    for (int r = 0; r < ROWS; r++) {
        printf("Row %d: ", r + 1);
        for (int c = 0; c < COLS; c++) {
            if (taken[r][c] == 1)
                printf("X ");
            else
                printf(". ");
        }
        printf("\n");
    }
}

void bookTicket() {
    struct Ticket t;
    printf("Passenger name: ");
    fgets(t.name, sizeof(t.name), stdin);
    t.name[strcspn(t.name, "\n")] = '\0';

    printf("Row and seat: ");
    scanf("%d %d", &t.row, &t.col);
    printf("Class (B/E): ");
    scanf(" %c", &t.seatClass);
    getchar();

    if (t.row < 1 || t.row > ROWS || t.col < 1 || t.col > COLS) {   // extra safety check
        printf("Invalid seat.\n");
        return;
    }
    if (taken[t.row - 1][t.col - 1] == 1) {                         // extra safety check
        printf("Seat is already taken.\n");
        return;
    }

    if (t.seatClass == 'B')
        t.price = BUSINESS_PRICE;
    else
        t.price = ECONOMY_PRICE;

    taken[t.row - 1][t.col - 1] = 1;
    tickets[ticketCount++] = t;
    printf("Ticket booked! Price: %.2f\n", t.price);
}

void cancelTicket() {
    int row, col;
    printf("Row and seat: ");
    scanf("%d %d", &row, &col);
    getchar();

    if (row < 1 || row > ROWS || col < 1 || col > COLS) {           // extra safety check
        printf("Invalid seat.\n");
        return;
    }
    if (!taken[row - 1][col - 1]) {
        printf("Seat is already free.\n");
        return;
    }
    taken[row - 1][col - 1] = 0;
    // also remove the ticket from the saved list (extra step)
    for (int i = 0; i < ticketCount; i++) {
        if (tickets[i].row == row && tickets[i].col == col) {
            tickets[i] = tickets[ticketCount - 1];
            ticketCount--;
            break;
        }
    }
    printf("Ticket cancelled.\n");
}

void saveFlight() {
    FILE *f = fopen("flight.txt", "w");
    if (f == NULL) {                       // extra safety check
        printf("Could not save the flight.\n");
        return;
    }
    for (int i = 0; i < ticketCount; i++) {
        fprintf(f, "%s %d %d %c %.2f\n", tickets[i].name,
                tickets[i].row, tickets[i].col,
                tickets[i].seatClass, tickets[i].price);
    }
    fclose(f);
    printf("Flight saved.\n");
}
