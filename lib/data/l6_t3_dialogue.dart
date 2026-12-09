import 'l1_t1_dialogue.dart';

const l6T3TalkToClerkHint = 'Talk to Mang Tony to start Task 3';
const l6T3GoToComputerHint =
    'Go to the water district computer to start Task 3';
const l6T3TaskCompleteHint = 'Level 6 Task 3 complete';
const l6T3TalkToClerkFirstMessage = 'Talk to Mang Tony to start Task 3.';
const l6T3TaskAlreadyCompletedMessage = 'Level 6 Task 3 already completed.';

const l6T3IntroDialogue = [
  DialogueLine(
    speaker: 'Mang Tony',
    text:
        'A customer who used a lot of water was charged the medium rate, '
        'not the highest!',
  ),
  DialogueLine(speaker: 'You', text: 'How do your rates work?'),
  DialogueLine(
    speaker: 'Mang Tony',
    text:
        'A small amount is the cheapest, a medium amount costs more, and a '
        'large amount costs the most.',
  ),
  DialogueLine(
    speaker: 'You',
    text:
        'The program checks the ranges from top to bottom, and the first '
        'match wins.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text:
        'So the order of the checks matters. A big number can match a small '
        'range first.',
  ),
  DialogueLine(
    speaker: 'Mang Tony',
    text: 'That would explain it. Find where the ladder goes wrong.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'I will tap the line, then choose the fix.',
  ),
];
