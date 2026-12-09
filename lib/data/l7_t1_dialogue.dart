import 'l1_t1_dialogue.dart';

const l7T1TalkToStoreOwnerHint = 'Talk to Aling Nena to start Task 1';
const l7T1GoToComputerHint = 'Go to the store computer to start Task 1';
const l7T1TaskCompleteHint = 'Level 7 Task 1 complete';
const l7T1TalkToStoreOwnerFirstMessage = 'Talk to Aling Nena to start Task 1.';
const l7T1TaskAlreadyCompletedMessage = 'Level 7 Task 1 already completed.';

const l7T1IntroDialogue = [
  DialogueLine(
    speaker: 'Aling Nena',
    text:
        'Come in, come in! Mang Tony told me you are the one who fixes things.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'I try. What is the trouble in the store?',
  ),
  DialogueLine(
    speaker: 'Aling Nena',
    text: 'Customers ask for an item, and only then do I find the shelf is empty.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'Then let us track your stock. What do you need to know about every item?',
  ),
  DialogueLine(
    speaker: 'Aling Nena',
    text: 'The name, how many I have, and the price.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'Three details, so one box per item, like the appointments at the clinic.',
  ),
  DialogueLine(
    speaker: 'Aling Nena',
    text:
        'And the jobs: add an item, view them, update stock, and warn me '
        'when it is low.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'Four functions in the header, plus the item box. Let us build it.',
  ),
];
