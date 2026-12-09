import 'l1_t1_dialogue.dart';

const l5T1TalkToLibrarianHint = 'Talk to Mrs. Garcia to start Task 1';
const l5T1GoToComputerHint = 'Go to the library computer to start Task 1';
const l5T1TaskCompleteHint = 'Level 5 Task 1 complete';
const l5T1TalkToLibrarianFirstMessage = 'Talk to Mrs. Garcia to start Task 1.';
const l5T1TaskAlreadyCompletedMessage = 'Level 5 Task 1 already completed.';

const l5T1IntroDialogue = [
  DialogueLine(
    speaker: 'Mrs. Garcia',
    text: 'Shh, but welcome. Ms. Santos told me you are the town’s programmer.',
  ),
  DialogueLine(speaker: 'You', text: 'I try. What is going on in the library?'),
  DialogueLine(
    speaker: 'Mrs. Garcia',
    text:
        'Students borrow books and forget them. My index cards cannot keep up.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'Is a book ever anything besides on the shelf or borrowed?',
  ),
  DialogueLine(
    speaker: 'Mrs. Garcia',
    text: 'No. It is either here or with a student. Nothing in between.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text:
        'Then we name the two states: AVAILABLE and BORROWED. They are easier '
        'to read than 0 and 1.',
  ),
  DialogueLine(
    speaker: 'Mrs. Garcia',
    text: 'And the jobs are add, view, borrow and return.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'Four functions in the header, plus the two names. Let us build it.',
  ),
];
