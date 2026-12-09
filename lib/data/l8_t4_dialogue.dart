import 'l1_t1_dialogue.dart';

const l8T4TalkToReceptionistHint = 'Talk to Ms. Villanueva to start Task 4';
const l8T4GoToComputerHint = 'Go to the reception computer to start Task 4';
const l8T4TaskCompleteHint = 'Level 8 Task 4 complete';
const l8T4TalkToReceptionistFirstMessage =
    'Talk to Ms. Villanueva to start Task 4.';
const l8T4TaskAlreadyCompletedMessage = 'Level 8 Task 4 already completed.';

const l8T4IntroDialogue = [
  DialogueLine(
    speaker: 'Ms. Villanueva',
    text: 'A guest stayed 3 nights, but the bill looks too small.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'The bill should be nights times the rate. What rate is that room?',
  ),
  DialogueLine(speaker: 'Ms. Villanueva', text: '1,000 a night, so 3,000.'),
  DialogueLine(
    speaker: 'You',
    text: 'The program printed less. Something in the math is wrong.',
  ),
  DialogueLine(
    speaker: 'Ms. Villanueva',
    text: 'It says 1,003, but it should be 3,000!',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'Look at how the bill is calculated. Find the buggy line.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'I will tap the line, then choose the fix.',
  ),
];
