#include <stdio.h>
#include <string.h>
#include "attendance_functions.h"

char students[MAX_STUDENTS][50];
char status[MAX_STUDENTS];
int studentCount = 0;

void addStudent() {
    if (studentCount >= MAX_STUDENTS) {    // extra safety check
        printf("Class is full.\n");
        return;
    }
    printf("Student name: ");
    fgets(students[studentCount], 50, stdin);
    students[studentCount][strcspn(students[studentCount], "\n")] = '\0';

    // new students start as absent
    status[studentCount] = 'A';
    studentCount++;
}

void markAttendance() {
    for (int i = 0; i < studentCount; i++) {
        char mark;
        printf("%s (P/A): ", students[i]);
        scanf(" %c", &mark);
        while (mark != 'P' && mark != 'A') {
            printf("Please type P or A: ");
            scanf(" %c", &mark);
        }
        status[i] = mark;
    }
}

void viewReport() {
    int present = 0;
    for (int i = 0; i < studentCount; i++) {
        printf("%s - %c\n", students[i], status[i]);
        if (status[i] == 'P')
            present++;
    }
    printf("Present: %d\n", present);
}
