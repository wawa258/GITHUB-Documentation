import 'l1_t1_dialogue.dart';

const l5T2TalkToLibrarianHint = 'Talk to Mrs. Garcia to start Task 2';
const l5T2GoToComputerHint = 'Go to the library computer to start Task 2';
const l5T2TaskCompleteHint = 'Level 5 Task 2 complete';
const l5T2TalkToLibrarianFirstMessage = 'Talk to Mrs. Garcia to start Task 2.';
const l5T2TaskAlreadyCompletedMessage = 'Level 5 Task 2 already completed.';

const l5T2IntroDialogue = [
  DialogueLine(
    speaker: 'Mrs. Garcia',
    text: 'I write a new card for every book that comes in.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'Type the title and author and the program saves them.',
  ),
  DialogueLine(
    speaker: 'Mrs. Garcia',
    text: 'Like writing a card, but it cannot get lost?',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'Exactly. And every new book starts as AVAILABLE.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text:
        'You have seen this pattern before: read a line with fgets, trim the '
        'Enter key, store it.',
  ),
  DialogueLine(speaker: 'Mrs. Garcia', text: 'And each book gets its own ID?'),
  DialogueLine(
    speaker: 'You',
    text: 'Yes, so we can find it later when it is borrowed.',
  ),
  DialogueLine(speaker: 'Mrs. Garcia', text: 'Good. Let us add some books.'),
];
