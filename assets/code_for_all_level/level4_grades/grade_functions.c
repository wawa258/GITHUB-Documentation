#include <stdio.h>
#include <string.h>
#include "grade_functions.h"

struct Student students[MAX_STUDENTS];
int studentCount = 0;

float computeAverage(float a, float b, float c) {
    return (a + b + c) / 3;
}

void addGrades() {
    if (studentCount >= MAX_STUDENTS) {    // extra safety check
        printf("Class is full.\n");
        return;
    }
    struct Student s;
    printf("Name: ");
    fgets(s.name, sizeof(s.name), stdin);
    s.name[strcspn(s.name, "\n")] = '\0';

    for (int i = 0; i < 3; i++) {
        printf("Grade %d: ", i + 1);
        scanf("%f", &s.grades[i]);
    }
    getchar();

    s.average = computeAverage(s.grades[0], s.grades[1], s.grades[2]);
    students[studentCount] = s;
    studentCount++;
}

void viewGrades() {
    for (int i = 0; i < studentCount; i++) {
        printf("%s: %.2f\n", students[i].name, students[i].average);
    }
}

void showSummary() {
    if (studentCount == 0) {               // extra safety check
        printf("No students yet.\n");
        return;
    }
    float total = 0;
    float highest = students[0].average;
    float lowest = students[0].average;
    for (int i = 0; i < studentCount; i++) {
        total += students[i].average;
        if (students[i].average > highest)
            highest = students[i].average;
        if (students[i].average < lowest)
            lowest = students[i].average;
    }
    printf("Class average: %.2f\n", total / studentCount);
    printf("Highest: %.2f\n", highest);
    printf("Lowest: %.2f\n", lowest);
}
