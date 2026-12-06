import 'l1_t1_dialogue.dart';

const l3T1TalkToDoctorHint = 'Talk to Dr. Reyes to start Task 1';
const l3T1GoToComputerHint = 'Go to the clinic computer to start Task 1';
const l3T1TaskCompleteHint = 'Level 3 Task 1 complete';
const l3T1TalkToDoctorFirstMessage = 'Talk to Dr. Reyes to start Task 1.';
const l3T1TaskAlreadyCompletedMessage = 'Level 3 Task 1 already completed.';

const l3T1IntroDialogue = [
  DialogueLine(
    speaker: 'Dr. Reyes',
    text: 'Welcome to the clinic. Please mind the queue.',
  ),
  DialogueLine(speaker: 'You', text: 'Mr. Cruz sent me. Tell me what’s wrong.'),
  DialogueLine(
    speaker: 'Dr. Reyes',
    text:
        'For every patient I write the name, age, doctor, date, time and '
        'reason. It’s scattered all over the notebook.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'That’s a lot of separate pieces. What if we keep them together in one box?',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'That’s a struct. One box with a slot for each detail.',
  ),
  DialogueLine(
    speaker: 'Dr. Reyes',
    text: 'And the jobs are book, view, search and cancel.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'Four functions, listed in the header with the struct. We also set a limit.',
  ),
  DialogueLine(
    speaker: 'Dr. Reyes',
    text: 'One hundred is plenty. We are not a hospital.',
  ),
];
