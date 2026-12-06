import 'l1_t1_dialogue.dart';

const l3T2TalkToDoctorHint = 'Talk to Dr. Reyes to start Task 2';
const l3T2GoToComputerHint = 'Go to the clinic computer to start Task 2';
const l3T2TaskCompleteHint = 'Level 3 Task 2 complete';
const l3T2TalkToDoctorFirstMessage = 'Talk to Dr. Reyes to start Task 2.';
const l3T2TaskAlreadyCompletedMessage = 'Level 3 Task 2 already completed.';

const l3T2IntroDialogue = [
  DialogueLine(
    speaker: 'Dr. Reyes',
    text: 'Patients line up while I search my notebook for an empty line.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'The program will ask for each detail and fill one box.',
  ),
  DialogueLine(
    speaker: 'Dr. Reyes',
    text: 'Name, age, doctor, date, time, reason?',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'All six. Text uses fgets, like at the school. The age uses scanf.',
  ),
  DialogueLine(
    speaker: 'Dr. Reyes',
    text: 'What about the Enter key left after the age?',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text:
        'Good catch. After scanf we clear the leftover Enter, or the next '
        'fgets reads an empty line.',
  ),
  DialogueLine(
    speaker: 'You',
    text:
        'Then the program gives it an ID number, saves it and counts one more.',
  ),
  DialogueLine(
    speaker: 'Dr. Reyes',
    text: 'No more hunting for empty lines. Let’s build it.',
  ),
];
