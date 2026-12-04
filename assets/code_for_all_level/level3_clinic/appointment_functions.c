#include <stdio.h>
#include <string.h>
#include "appointment_functions.h"

struct Appointment appointments[MAX_APPOINTMENTS];
int appointmentCount = 0;

void clearInput() {
    int ch;
    while ((ch = getchar()) != '\n' && ch != EOF) { }
}

void bookAppointment() {
    if (appointmentCount >= MAX_APPOINTMENTS) {   // extra safety check
        printf("Appointment list is full.\n");
        return;
    }
    struct Appointment a;
    a.id = appointmentCount + 1;
    a.active = 1;

    printf("Patient Name: ");
    fgets(a.patientName, sizeof(a.patientName), stdin);
    a.patientName[strcspn(a.patientName, "\n")] = '\0';

    printf("Age: ");
    scanf("%d", &a.age);
    clearInput();

    // the rest of the details (not shown in the puzzle)
    printf("Doctor: ");
    fgets(a.doctor, sizeof(a.doctor), stdin);
    a.doctor[strcspn(a.doctor, "\n")] = '\0';
    printf("Date: ");
    fgets(a.date, sizeof(a.date), stdin);
    a.date[strcspn(a.date, "\n")] = '\0';
    printf("Time: ");
    fgets(a.time, sizeof(a.time), stdin);
    a.time[strcspn(a.time, "\n")] = '\0';
    printf("Reason: ");
    fgets(a.reason, sizeof(a.reason), stdin);
    a.reason[strcspn(a.reason, "\n")] = '\0';

    appointments[appointmentCount] = a;
    appointmentCount++;
    printf("Appointment booked! ID %d\n", a.id);
}

void viewAppointments() {
    int found = 0;
    for (int i = 0; i < appointmentCount; i++) {
        if (appointments[i].active == 1) {
            printf("ID %d: %s\n", appointments[i].id, appointments[i].patientName);
            found = 1;
        }
    }
    if (!found)
        printf("No active appointments found.\n");
}

void searchAppointment() {
    char name[50];
    int found = 0;

    printf("Enter patient name: ");
    fgets(name, sizeof(name), stdin);
    name[strcspn(name, "\n")] = '\0';

    for (int i = 0; i < appointmentCount; i++) {
        if (appointments[i].active == 1 &&
            strstr(appointments[i].patientName, name) != NULL) {
            printf("ID %d: %s\n", appointments[i].id, appointments[i].patientName);
            found = 1;
        }
    }
    if (!found)
        printf("No appointment found.\n");
}

void cancelAppointment() {
    int id;
    printf("Enter Appointment ID: ");
    scanf("%d", &id);
    clearInput();
    for (int i = 0; i < appointmentCount; i++) {
        if (appointments[i].id == id) {
            appointments[i].active = 0;
            printf("Appointment cancelled.\n");
            return;
        }
    }
    printf("Appointment not found.\n");
}
