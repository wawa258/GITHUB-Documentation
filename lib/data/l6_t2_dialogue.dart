import 'l1_t1_dialogue.dart';

const l6T2TalkToClerkHint = 'Talk to Mang Tony to start Task 2';
const l6T2GoToComputerHint =
    'Go to the water district computer to start Task 2';
const l6T2TaskCompleteHint = 'Level 6 Task 2 complete';
const l6T2TalkToClerkFirstMessage = 'Talk to Mang Tony to start Task 2.';
const l6T2TaskAlreadyCompletedMessage = 'Level 6 Task 2 already completed.';

const l6T2IntroDialogue = [
  DialogueLine(
    speaker: 'Mang Tony',
    text: 'Every month I read the meter and write it next to last month’s reading.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'Then the difference is how much water they used.',
  ),
  DialogueLine(
    speaker: 'Mang Tony',
    text: 'Yes. Current reading minus previous reading.',
  ),
  DialogueLine(
    speaker: 'You',
    text:
        'The program will ask for the name, the previous reading and the '
        'current one, then subtract.',
  ),
  DialogueLine(
    speaker: 'Mang Tony',
    text: 'No more mistakes in my subtraction?',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'No. The computer does the math the same way every time.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text:
        'Pieces to place: read the name, read both readings, subtract, '
        'store the usage.',
  ),
  DialogueLine(speaker: 'Mang Tony', text: 'Good. Let us see it.'),
];
