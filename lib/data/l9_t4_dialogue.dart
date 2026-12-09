import 'l1_t1_dialogue.dart';

const l9T4TalkToDriverHint = 'Talk to Mang Rodel to start Task 4';
const l9T4GoToComputerHint = 'Go to the bus terminal computer to start Task 4';
const l9T4TaskCompleteHint = 'Level 9 Task 4 complete';
const l9T4TalkToDriverFirstMessage = 'Talk to Mang Rodel to start Task 4.';
const l9T4TaskAlreadyCompletedMessage = 'Level 9 Task 4 already completed.';

const l9T4IntroDialogue = [
  DialogueLine(
    speaker: 'Mang Rodel',
    text: 'A passenger typed row 15 and the program went crazy.',
  ),
  DialogueLine(speaker: 'You', text: 'How many rows does your bus have?'),
  DialogueLine(speaker: 'Mang Rodel', text: 'Ten. Only ten.'),
  DialogueLine(
    speaker: 'You',
    text:
        'So row 15 does not exist. The program must check the row and seat '
        'before using them.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text:
        'Using a number outside the grid reads memory that is not yours. '
        'Find the line that lets a bad number through.',
  ),
  DialogueLine(speaker: 'Mang Rodel', text: 'Fix it before the next trip.'),
  DialogueLine(
    speaker: 'You',
    text: 'I will tap the buggy line, then choose the fix.',
  ),
];
