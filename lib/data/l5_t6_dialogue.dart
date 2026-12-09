import 'l1_t1_dialogue.dart';

const l5T6TalkToLibrarianHint = 'Talk to Mrs. Garcia to start Task 6';
const l5T6GoToComputerHint = 'Go to the library computer to start Task 6';
const l5T6TaskCompleteHint = 'Level 5 Task 6 complete';
const l5T6TalkToLibrarianFirstMessage = 'Talk to Mrs. Garcia to start Task 6.';
const l5T6TaskAlreadyCompletedMessage = 'Level 5 Task 6 already completed.';

const l5T6IntroDialogue = [
  DialogueLine(
    speaker: 'Mrs. Garcia',
    text: 'My student helpers need to run this when I am not here.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'The menu has five choices: add, view, borrow, return and exit.',
  ),
  DialogueLine(speaker: 'Mrs. Garcia', text: 'And it keeps running all day?'),
  DialogueLine(speaker: 'You', text: 'Until someone picks Exit.'),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'Five choices, so five cases. Each case calls one function.',
  ),
  DialogueLine(
    speaker: 'Mrs. Garcia',
    text: 'What if a helper presses the wrong number?',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'The default case says invalid choice and shows the menu again.',
  ),
  DialogueLine(speaker: 'Mrs. Garcia', text: 'Wonderful. Let us finish it.'),
];
