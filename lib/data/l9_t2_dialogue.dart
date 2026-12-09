import 'l1_t1_dialogue.dart';

const l9T2TalkToDriverHint = 'Talk to Mang Rodel to start Task 2';
const l9T2GoToComputerHint = 'Go to the bus terminal computer to start Task 2';
const l9T2TaskCompleteHint = 'Level 9 Task 2 complete';
const l9T2TalkToDriverFirstMessage = 'Talk to Mang Rodel to start Task 2.';
const l9T2TaskAlreadyCompletedMessage = 'Level 9 Task 2 already completed.';

const l9T2IntroDialogue = [
  DialogueLine(
    speaker: 'Mang Rodel',
    text:
        'People shout “that’s my seat!” because they cannot see what is taken.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'The program prints the whole grid: free seats as 0 and taken seats as X.',
  ),
  DialogueLine(speaker: 'Mang Rodel', text: 'Row by row, like on the ticket?'),
  DialogueLine(
    speaker: 'You',
    text: 'Yes. One loop goes down the rows, and another loop goes across the seats.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text:
        'A loop inside a loop. The outer loop picks the row and the inner '
        'loop picks the seat.',
  ),
  DialogueLine(
    speaker: 'Mang Rodel',
    text: 'What do I see at the end of each row?',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'A new line, so the next row starts below.',
  ),
  DialogueLine(speaker: 'Mang Rodel', text: 'Let us build it.'),
];
