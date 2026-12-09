import 'l1_t1_dialogue.dart';

const l2T2GoToComputerHint = 'Go to Mr. Cruz’s computer to start Task 2';
const l2T2TaskCompleteHint = 'Level 2 Task 2 complete';
const l2T2TalkToMrCruzFirstMessage = 'Talk to Mr. Cruz to start Task 2.';
const l2T2TaskAlreadyCompletedMessage = 'Level 2 Task 2 already completed.';

const l2T2IntroDialogue = [
  DialogueLine(
    speaker: 'Mr. Cruz',
    text: 'First I need to put my students into the system.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'You type each name and the program saves it.',
  ),
  DialogueLine(
    speaker: 'Mr. Cruz',
    text:
        'My students have names like Maria Santos, with a space in the middle.',
  ),
  DialogueLine(
    speaker: 'You',
    text:
        'A plain scanf stops at the space and saves only “Maria”. We use fgets '
        'to read the whole line.',
  ),
  DialogueLine(
    speaker: 'Mr. Cruz',
    text: 'And the Enter key at the end of the line?',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'fgets keeps it, so we trim it off with strcspn.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text:
        'You will see this pattern many times. Read the line, trim the Enter '
        'key, store the name, add one to the count.',
  ),
  DialogueLine(speaker: 'Mr. Cruz', text: 'Good. Let’s see it.'),
];
