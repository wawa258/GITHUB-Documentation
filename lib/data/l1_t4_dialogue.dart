import 'l1_t1_dialogue.dart';

const l1T4TalkToMiaHint = 'Talk to Mia';
const l1T4GoToComputerHint = 'Go to the computer to start Task 4';
const l1T4TaskCompleteHint = 'Task 4 complete';
const l1T4TalkToMiaFirstMessage = 'Talk to Mia to start Task 4.';
const l1T4TaskAlreadyCompletedMessage = 'Task 4 already completed.';

const l1T4IntroDialogue = [
  DialogueLine(
    speaker: 'Mia',
    text: 'Something is wrong! I chose task 2, but task 3 got the [x].',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'Let me look. How many tasks did you add?',
  ),
  DialogueLine(
    speaker: 'Mia',
    text: 'Three: “Buy notebook”, “Do laundry” and “Study C”.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'You counted from 1, but the program counts from 0. The list starts at 0.',
  ),
  DialogueLine(
    speaker: 'Mia',
    text: 'So the program is always one step ahead of me?',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'Exactly. Adjust the number before using it as the list position.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'Find the line where the chosen number is used as the position.',
  ),
  DialogueLine(
    speaker: 'Mia',
    text: 'Please fix it. I don’t want to tick off “Study C” before I study!',
  ),
];

const l1T4ClosingDialogue = DialogueLine(
  speaker: 'Mia',
  text: 'It works! Choosing task 2 now marks “Do laundry”, not “Study C”.',
);
