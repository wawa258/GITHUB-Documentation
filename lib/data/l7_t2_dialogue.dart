import 'l1_t1_dialogue.dart';

const l7T2TalkToStoreOwnerHint = 'Talk to Aling Nena to start Task 2';
const l7T2GoToComputerHint = 'Go to the store computer to start Task 2';
const l7T2TaskCompleteHint = 'Level 7 Task 2 complete';
const l7T2TalkToStoreOwnerFirstMessage = 'Talk to Aling Nena to start Task 2.';
const l7T2TaskAlreadyCompletedMessage = 'Level 7 Task 2 already completed.';

const l7T2IntroDialogue = [
  DialogueLine(
    speaker: 'Aling Nena',
    text: 'Boxes of soap, noodles and sugar arrive and customers are already waiting.',
  ),
  DialogueLine(
    speaker: 'You',
    text:
        'Then entering an item should take seconds. Type the name, the quantity '
        'and the price once.',
  ),
  DialogueLine(
    speaker: 'Aling Nena',
    text: 'Like the book cards at the library?',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'The same idea. You have done this before.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text:
        'The name uses fgets. The quantity and the price use scanf. Do not '
        'forget to clear the leftover Enter.',
  ),
  DialogueLine(speaker: 'Aling Nena', text: 'And the price can have decimals?'),
  DialogueLine(speaker: 'You', text: 'Yes. Price is a float.'),
  DialogueLine(speaker: 'Aling Nena', text: 'Good. Let us add the soap first.'),
];
