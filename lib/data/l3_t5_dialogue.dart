import 'l1_t1_dialogue.dart';

const l3T5TalkToDoctorHint = 'Talk to Dr. Reyes to start Task 5';
const l3T5GoToComputerHint = 'Go to the clinic computer to start Task 5';
const l3T5TaskCompleteHint = 'Level 3 Task 5 complete';
const l3T5TalkToDoctorFirstMessage = 'Talk to Dr. Reyes to start Task 5.';
const l3T5TaskAlreadyCompletedMessage = 'Level 3 Task 5 already completed.';

const l3T5IntroDialogue = [
  DialogueLine(
    speaker: 'Dr. Reyes',
    text: 'I cancelled appointment 3, but it’s still in the list!',
  ),
  DialogueLine(speaker: 'You', text: 'How does the program cancel it?'),
  DialogueLine(speaker: 'Dr. Reyes', text: 'I thought it deleted it.'),
  DialogueLine(
    speaker: 'You',
    text: 'We don’t erase anything. We change active from 1 to 0, and the list skips it.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'Find the line that should set active to 0.',
  ),
  DialogueLine(
    speaker: 'Dr. Reyes',
    text: 'Quickly please, my next patient is waiting.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'I’ll tap the buggy line first, then choose the fix.',
  ),
];
