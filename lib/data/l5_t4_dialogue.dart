import 'l1_t1_dialogue.dart';

const l5T4TalkToLibrarianHint = 'Talk to Mrs. Garcia to start Task 4';
const l5T4GoToComputerHint = 'Go to the library computer to start Task 4';
const l5T4TaskCompleteHint = 'Level 5 Task 4 complete';
const l5T4TalkToLibrarianFirstMessage = 'Talk to Mrs. Garcia to start Task 4.';
const l5T4TaskAlreadyCompletedMessage = 'Level 5 Task 4 already completed.';

const l5T4IntroDialogue = [
  DialogueLine(
    speaker: 'Mrs. Garcia',
    text: 'Two students walked out with the same book last week!',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'That will not happen again. The program finds the book by its ID.',
  ),
  DialogueLine(speaker: 'Mrs. Garcia', text: 'And then?'),
  DialogueLine(
    speaker: 'You',
    text:
        'It checks the status. If it is AVAILABLE, it changes it to BORROWED.',
  ),
  DialogueLine(speaker: 'Mrs. Garcia', text: 'And if it is already borrowed?'),
  DialogueLine(
    speaker: 'You',
    text: 'It tells the student the book is not available.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text:
        'This is the same search-and-found-flag pattern from the clinic. '
        'Only the check inside is new.',
  ),
  DialogueLine(
    speaker: 'Mrs. Garcia',
    text: 'Then no more arguments at the desk.',
  ),
];
