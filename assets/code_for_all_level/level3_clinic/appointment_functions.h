#ifndef APPOINTMENT_FUNCTIONS_H
#define APPOINTMENT_FUNCTIONS_H

#define MAX_APPOINTMENTS 100

struct Appointment {
    int id;
    char patientName[50];
    int age;
    char doctor[50];
    char date[20];
    char time[20];
    char reason[100];
    int active;
};

void bookAppointment();
void viewAppointments();
void searchAppointment();
void cancelAppointment();

#endif
