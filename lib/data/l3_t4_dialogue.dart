import 'l1_t1_dialogue.dart';

const l3T4TalkToDoctorHint = 'Talk to Dr. Reyes to start Task 4';
const l3T4GoToComputerHint = 'Go to the clinic computer to start Task 4';
const l3T4TaskCompleteHint = 'Level 3 Task 4 complete';
const l3T4TalkToDoctorFirstMessage = 'Talk to Dr. Reyes to start Task 4.';
const l3T4TaskAlreadyCompletedMessage = 'Level 3 Task 4 already completed.';

const l3T4IntroDialogue = [
  DialogueLine(speaker: 'Dr. Reyes', text: 'Ana just called. Is she booked?'),
  DialogueLine(
    speaker: 'You',
    text: 'You type Ana, and the program checks every appointment.',
  ),
  DialogueLine(
    speaker: 'Dr. Reyes',
    text: 'What if I only remember part of her name?',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'The function strstr checks whether a name contains the text you typed.',
  ),
  DialogueLine(speaker: 'Dr. Reyes', text: 'And if nobody matches?'),
  DialogueLine(
    speaker: 'You',
    text: 'The same found flag as before. If nothing printed, it says no appointment found.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'You used this flag in viewAppointments. Same idea, with a new check inside the loop.',
  ),
  DialogueLine(speaker: 'Dr. Reyes', text: 'Good. Let’s put it together.'),
];
