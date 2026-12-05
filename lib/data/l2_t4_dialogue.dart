import 'l1_t1_dialogue.dart';

const l2T4GoToComputerHint = 'Go to Mr. Cruz’s computer to start Task 4';
const l2T4TaskCompleteHint = 'Level 2 Task 4 complete';
const l2T4TalkToMrCruzFirstMessage = 'Talk to Mr. Cruz to start Task 4.';
const l2T4TaskAlreadyCompletedMessage = 'Level 2 Task 4 already completed.';

const l2T4IntroDialogue = [
  DialogueLine(
    speaker: 'Mr. Cruz',
    text: 'I pressed X by mistake and now the report is wrong!',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'The program accepted a letter it should have rejected.',
  ),
  DialogueLine(speaker: 'Mr. Cruz', text: 'Shouldn’t it only take P or A?'),
  DialogueLine(
    speaker: 'You',
    text: 'Yes. It should keep asking until the answer is P or A.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'Find the line that checks the letter.',
  ),
  DialogueLine(
    speaker: 'Mr. Cruz',
    text: 'Please fix it before the principal sees this.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'I’ll tap the buggy line first, then choose the fix.',
  ),
];
