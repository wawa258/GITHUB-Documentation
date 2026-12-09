import 'l1_t1_dialogue.dart';

const l7T4TalkToStoreOwnerHint = 'Talk to Aling Nena to start Task 4';
const l7T4GoToComputerHint = 'Go to the store computer to start Task 4';
const l7T4TaskCompleteHint = 'Level 7 Task 4 complete';
const l7T4TalkToStoreOwnerFirstMessage = 'Talk to Aling Nena to start Task 4.';
const l7T4TaskAlreadyCompletedMessage = 'Level 7 Task 4 already completed.';

const l7T4IntroDialogue = [
  DialogueLine(
    speaker: 'Aling Nena',
    text: 'I just sold 3 cans of sardines. How do I change the number?',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'Find the item, then subtract 3 from its quantity.',
  ),
  DialogueLine(
    speaker: 'Aling Nena',
    text: 'And when a delivery comes, I add?',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'The same function. A positive number adds and a negative number removes.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text:
        'One rule: if she only has 2 left, the program must refuse. Stock '
        'cannot go below 0.',
  ),
  DialogueLine(
    speaker: 'Aling Nena',
    text: 'Good. Last week my notebook said minus four!',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'An if check blocks that. Let us build it.',
  ),
];
