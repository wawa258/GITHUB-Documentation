import 'l1_t1_dialogue.dart';

const l8T5TalkToReceptionistHint = 'Talk to Ms. Villanueva to start Task 5';
const l8T5GoToComputerHint = 'Go to the reception computer to start Task 5';
const l8T5TaskCompleteHint = 'Level 8 Task 5 complete';
const l8T5TalkToReceptionistFirstMessage =
    'Talk to Ms. Villanueva to start Task 5.';
const l8T5TaskAlreadyCompletedMessage = 'Level 8 Task 5 already completed.';

const l8T5IntroDialogue = [
  DialogueLine(
    speaker: 'Ms. Villanueva',
    text: 'My staff work in shifts, so it has to be easy.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'The menu shows three jobs: view rooms, reserve and check out.',
  ),
  DialogueLine(speaker: 'Ms. Villanueva', text: 'They press a number?'),
  DialogueLine(speaker: 'You', text: 'Yes, and the program does the rest.'),
  DialogueLine(
    speaker: 'Ms. Villanueva',
    text: 'And it keeps going until they exit?',
  ),
  DialogueLine(speaker: 'You', text: 'All day, if needed.'),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'Same loop, same switch. Only the three jobs are new.',
  ),
  DialogueLine(
    speaker: 'Ms. Villanueva',
    text: 'Then let us finish it. The night shift starts soon.',
  ),
];
