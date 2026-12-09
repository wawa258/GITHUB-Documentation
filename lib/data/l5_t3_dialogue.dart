import 'l1_t1_dialogue.dart';

const l5T3TalkToLibrarianHint = 'Talk to Mrs. Garcia to start Task 3';
const l5T3GoToComputerHint = 'Go to the library computer to start Task 3';
const l5T3TaskCompleteHint = 'Level 5 Task 3 complete';
const l5T3TalkToLibrarianFirstMessage = 'Talk to Mrs. Garcia to start Task 3.';
const l5T3TaskAlreadyCompletedMessage = 'Level 5 Task 3 already completed.';

const l5T3IntroDialogue = [
  DialogueLine(
    speaker: 'Mrs. Garcia',
    text: 'A student asks if a book is here, and I dig through the cards.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'The list will show every book with its status.',
  ),
  DialogueLine(
    speaker: 'Mrs. Garcia',
    text: 'Available or Borrowed, nothing else?',
  ),
  DialogueLine(
    speaker: 'You',
    text:
        'Nothing else. The loop checks the status of each book and prints the '
        'right word.',
  ),
  DialogueLine(
    speaker: 'Mrs. Garcia',
    text: 'So one look tells me everything.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'Yes. Here is the code. What will it print?',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'Check each book status number before you decide.',
  ),
  DialogueLine(
    speaker: 'Mrs. Garcia',
    text: 'I can already see the empty shelves filling up.',
  ),
];
