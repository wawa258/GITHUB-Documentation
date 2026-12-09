import 'l1_t1_dialogue.dart';

const l7T6TalkToStoreOwnerHint = 'Talk to Aling Nena to start Task 6';
const l7T6GoToComputerHint = 'Go to the store computer to start Task 6';
const l7T6TaskCompleteHint = 'Level 7 Task 6 complete';
const l7T6TalkToStoreOwnerFirstMessage = 'Talk to Aling Nena to start Task 6.';
const l7T6TaskAlreadyCompletedMessage = 'Level 7 Task 6 already completed.';

const l7T6IntroDialogue = [
  DialogueLine(
    speaker: 'Aling Nena',
    text: 'My helpers must use this when I am busy.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'The menu has five choices, from adding an item to the low-stock alert.',
  ),
  DialogueLine(
    speaker: 'Aling Nena',
    text: 'And it comes back to the menu after each one?',
  ),
  DialogueLine(speaker: 'You', text: 'Every time, until someone picks Exit.'),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'Five choices means five cases. The same loop you have used six times now.',
  ),
  DialogueLine(
    speaker: 'Aling Nena',
    text: 'Then I am not afraid of it anymore.',
  ),
  DialogueLine(speaker: 'You', text: 'Let us finish it.'),
];
