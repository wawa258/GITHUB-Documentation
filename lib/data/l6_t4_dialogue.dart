import 'l1_t1_dialogue.dart';

const l6T4TalkToClerkHint = 'Talk to Mang Tony to start Task 4';
const l6T4GoToComputerHint =
    'Go to the water district computer to start Task 4';
const l6T4TaskCompleteHint = 'Level 6 Task 4 complete';
const l6T4TalkToClerkFirstMessage = 'Talk to Mang Tony to start Task 4.';
const l6T4TaskAlreadyCompletedMessage = 'Level 6 Task 4 already completed.';

const l6T4IntroDialogue = [
  DialogueLine(
    speaker: 'Mang Tony',
    text: 'At month-end I print everyone’s bill.',
  ),
  DialogueLine(
    speaker: 'You',
    text:
        'The table lists each customer and the amount, one customer per line.',
  ),
  DialogueLine(speaker: 'Mang Tony', text: 'Pesos and centavos, please.'),
  DialogueLine(
    speaker: 'You',
    text: 'Two decimals, with %.2f, so it always shows centavos.',
  ),
  DialogueLine(speaker: 'Mang Tony', text: 'And the names line up?'),
  DialogueLine(
    speaker: 'You',
    text: 'The print format keeps the columns aligned.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text:
        'Read the print line carefully. Spaces and decimals in the format '
        'change what appears.',
  ),
  DialogueLine(speaker: 'Mang Tony', text: 'Let us see the table.'),
];
