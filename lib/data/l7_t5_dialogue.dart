import 'l1_t1_dialogue.dart';

const l7T5TalkToStoreOwnerHint = 'Talk to Aling Nena to start Task 5';
const l7T5GoToComputerHint = 'Go to the store computer to start Task 5';
const l7T5TaskCompleteHint = 'Level 7 Task 5 complete';
const l7T5TalkToStoreOwnerFirstMessage = 'Talk to Aling Nena to start Task 5.';
const l7T5TaskAlreadyCompletedMessage = 'Level 7 Task 5 already completed.';

const l7T5IntroDialogue = [
  DialogueLine(
    speaker: 'Aling Nena',
    text: 'Soap has only 2 left, but there is no alert!',
  ),
  DialogueLine(speaker: 'You', text: 'What limit did you set?'),
  DialogueLine(speaker: 'Aling Nena', text: 'Anything below 5 should warn me.'),
  DialogueLine(
    speaker: 'You',
    text: 'So the program should list every item with quantity below 5.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'Check the comparison. One wrong sign and the alert never fires.',
  ),
  DialogueLine(
    speaker: 'Aling Nena',
    text: 'Please fix it before I run out for real.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'I will tap the buggy line, then choose the fix.',
  ),
];
