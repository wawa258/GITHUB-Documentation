import 'l1_t1_dialogue.dart';

const l9T3TalkToDriverHint = 'Talk to Mang Rodel to start Task 3';
const l9T3GoToComputerHint = 'Go to the bus terminal computer to start Task 3';
const l9T3TaskCompleteHint = 'Level 9 Task 3 complete';
const l9T3TalkToDriverFirstMessage = 'Talk to Mang Rodel to start Task 3.';
const l9T3TaskAlreadyCompletedMessage = 'Level 9 Task 3 already completed.';

const l9T3IntroDialogue = [
  DialogueLine(speaker: 'Mang Rodel', text: 'A passenger wants row 2, seat 3.'),
  DialogueLine(
    speaker: 'You',
    text: 'The program puts a 1 at that spot in the grid.',
  ),
  DialogueLine(speaker: 'Mang Rodel', text: 'And the map shows it?'),
  DialogueLine(speaker: 'You', text: 'Yes, a 1 prints as an X.'),
  DialogueLine(speaker: 'Mang Rodel', text: 'So if I show the seats again...'),
  DialogueLine(
    speaker: 'You',
    text: 'That seat is taken, and everyone can see it.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text:
        'Remember that the grid starts counting at 0, so row 2, seat 3 is '
        'position [1][2].',
  ),
  DialogueLine(speaker: 'Mang Rodel', text: 'What will the map look like?'),
];
