#include <stdio.h>
#include "bus_functions.h"

int seats[ROWS][COLS];

void showSeats() {
    for (int r = 0; r < ROWS; r++) {
        for (int c = 0; c < COLS; c++) {
            if (seats[r][c] == 1)
                printf("X ");
            else
                printf("0 ");
        }
        printf("\n");
    }
}

void reserveSeat() {
    int row, col;
    printf("Row: ");
    scanf("%d", &row);
    printf("Seat: ");
    scanf("%d", &col);
    if (row < 1 || row > ROWS || col < 1 || col > COLS) {
        printf("Invalid seat.\n");
        return;
    }
    if (seats[row - 1][col - 1] == 1) {
        printf("Seat is already taken.\n");
        return;
    }
    seats[row - 1][col - 1] = 1;
    printf("Seat reserved!\n");
}

void cancelSeat() {
    int row, col;
    printf("Row: ");
    scanf("%d", &row);
    printf("Seat: ");
    scanf("%d", &col);
    if (row < 1 || row > ROWS || col < 1 || col > COLS) {
        printf("Invalid seat.\n");
        return;
    }
    seats[row - 1][col - 1] = 0;
    printf("Seat cancelled.\n");
}
