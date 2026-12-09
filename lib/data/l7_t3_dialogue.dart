import 'l1_t1_dialogue.dart';

const l7T3TalkToStoreOwnerHint = 'Talk to Aling Nena to start Task 3';
const l7T3GoToComputerHint = 'Go to the store computer to start Task 3';
const l7T3TaskCompleteHint = 'Level 7 Task 3 complete';
const l7T3TalkToStoreOwnerFirstMessage = 'Talk to Aling Nena to start Task 3.';
const l7T3TaskAlreadyCompletedMessage = 'Level 7 Task 3 already completed.';

const l7T3IntroDialogue = [
  DialogueLine(
    speaker: 'Aling Nena',
    text: 'How much is my stock worth tonight?',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'The list shows each item with its quantity and its total value.',
  ),
  DialogueLine(speaker: 'Aling Nena', text: 'Total value?'),
  DialogueLine(
    speaker: 'You',
    text: 'Quantity times price. Ten pieces at 5 each shows 50.',
  ),
  DialogueLine(speaker: 'Aling Nena', text: 'And the decimals?'),
  DialogueLine(speaker: 'You', text: 'Two decimals again, with %.2f.'),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'Do the multiplication yourself first, then match it to the printed format.',
  ),
  DialogueLine(
    speaker: 'Aling Nena',
    text: 'I love knowing this before I close the store.',
  ),
];
