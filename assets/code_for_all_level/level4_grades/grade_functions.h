#ifndef GRADE_FUNCTIONS_H
#define GRADE_FUNCTIONS_H

#define MAX_STUDENTS 30

struct Student {
    char name[50];
    float grades[3];
    float average;
};

float computeAverage(float a, float b, float c);
void addGrades();
void viewGrades();
void showSummary();

#endif
