import 'l1_t1_dialogue.dart';

const l3T3TalkToDoctorHint = 'Talk to Dr. Reyes to start Task 3';
const l3T3GoToComputerHint = 'Go to the clinic computer to start Task 3';
const l3T3TaskCompleteHint = 'Level 3 Task 3 complete';
const l3T3TalkToDoctorFirstMessage = 'Talk to Dr. Reyes to start Task 3.';
const l3T3TaskAlreadyCompletedMessage = 'Level 3 Task 3 already completed.';

const l3T3IntroDialogue = [
  DialogueLine(
    speaker: 'Dr. Reyes',
    text:
        'Each morning I want to see who is coming, but not the cancelled ones.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'Every appointment has an active mark. 1 means still booked and 0 means cancelled.',
  ),
  DialogueLine(speaker: 'Dr. Reyes', text: 'So the list only shows the 1s?'),
  DialogueLine(
    speaker: 'You',
    text: 'Yes. The loop checks every appointment and prints only the active ones.',
  ),
  DialogueLine(speaker: 'Dr. Reyes', text: 'What if nobody is booked?'),
  DialogueLine(
    speaker: 'You',
    text:
        'A flag remembers if anything was printed. If not, it says “No active '
        'appointments found.”',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'Trace the loop. Check which appointments are active before you answer.',
  ),
  DialogueLine(
    speaker: 'Dr. Reyes',
    text: 'Let’s see who my first patient is.',
  ),
];
