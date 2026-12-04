import 'l1_t1_dialogue.dart';

const l1T3TalkToMiaHint = 'Talk to Mia';
const l1T3GoToComputerHint = 'Go to the computer to start Task 3';
const l1T3TaskCompleteHint = 'Task 3 complete';
const l1T3TalkToMiaFirstMessage = 'Talk to Mia to start Task 3.';
const l1T3TaskAlreadyCompletedMessage = 'Task 3 already completed.';

const l1T3IntroDialogue = [
  DialogueLine(
    speaker: 'Mia',
    text: 'Now I want to see everything I have to do, on one screen.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'The program goes through the list one task at a time and prints each one.',
  ),
  DialogueLine(speaker: 'Mia', text: 'And the tasks I already finished?'),
  DialogueLine(
    speaker: 'You',
    text: 'They get an [x]. The unfinished ones get an empty [ ].',
  ),
  DialogueLine(speaker: 'Mia', text: "So I can see at a glance what's left?"),
  DialogueLine(
    speaker: 'You',
    text: "Yes. Here's the code that does it. Read it carefully.",
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text:
        'Follow the loop one task at a time and check each done mark. '
        'What will the screen show?',
  ),
  DialogueLine(speaker: 'Mia', text: "I can't wait to see my list!"),
];

const l1T3ClosingDialogue = DialogueLine(
  speaker: 'Mia',
  text: 'Now I can see every task and which ones I have finished!',
);
