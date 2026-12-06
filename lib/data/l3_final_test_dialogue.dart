import 'l1_t1_dialogue.dart';

const l3FinalTestHint = 'Talk to Dr. Reyes to test your system';
const l3LevelCompleteHint = 'Level 3 complete';

const l3FinalTestIntroDialogue = [
  DialogueLine(
    speaker: 'Dr. Reyes',
    text: 'Four jobs, one menu. Does each one really work?',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'Only a test can tell. Book, view, search and cancel, in that order.',
  ),
  DialogueLine(speaker: 'You', text: 'Let’s test it.'),
  DialogueLine(
    speaker: 'Dr. Reyes',
    text: 'I’ll book two patients, search for Ana, then cancel the second one.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'Running the program now. Watch the screen.',
  ),
];

const l3FinaleDialogue = [
  DialogueLine(
    speaker: 'Dr. Reyes',
    text: 'Look at the waiting room. Nobody is crowding the door asking what time they are booked.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'Book, View, Search and Cancel all work from the menu.',
  ),
  DialogueLine(
    speaker: 'Dr. Reyes',
    text: 'I searched for a patient and found the appointment right away. I cancelled one too, and nothing got mixed up.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'Level 3 complete: appointment_functions.h, bookAppointment, viewAppointments, searchAppointment, cancelAppointment and main.c.',
  ),
  DialogueLine(
    speaker: 'Dr. Reyes',
    text: 'I can spend my time on patients now, not on paperwork.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'That’s what the program is for. It keeps the schedule so you can focus on your work.',
  ),
  DialogueLine(
    speaker: 'Dr. Reyes',
    text: 'Thank you. The clinic runs better already.',
  ),
];
