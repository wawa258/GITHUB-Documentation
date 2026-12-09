import 'l1_t1_dialogue.dart';

const l5T5TalkToLibrarianHint = 'Talk to Mrs. Garcia to start Task 5';
const l5T5GoToComputerHint = 'Go to the library computer to start Task 5';
const l5T5TaskCompleteHint = 'Level 5 Task 5 complete';
const l5T5TalkToLibrarianFirstMessage = 'Talk to Mrs. Garcia to start Task 5.';
const l5T5TaskAlreadyCompletedMessage = 'Level 5 Task 5 already completed.';

const l5T5IntroDialogue = [
  DialogueLine(
    speaker: 'Mrs. Garcia',
    text: 'A student returned a book, but it still says Borrowed.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'Did you pick the right ID when you returned it?',
  ),
  DialogueLine(speaker: 'Mrs. Garcia', text: 'Yes, I checked twice.'),
  DialogueLine(
    speaker: 'You',
    text: 'Then the program found the book but did not change it back.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'Find the line that changes the status.',
  ),
  DialogueLine(
    speaker: 'Mrs. Garcia',
    text: 'Please hurry, there is a line of students waiting.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'I will tap the buggy line, then choose the fix.',
  ),
];
