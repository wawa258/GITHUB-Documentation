import 'l1_t1_dialogue.dart';

const l10T5TalkToAirportManagerHint = 'Talk to Captain Lim to start Task 5';
const l10T5GoToComputerHint =
    'Go to the airport office computer to start Task 5';
const l10T5TaskCompleteHint = 'Level 10 Task 5 complete';
const l10T5TalkToAirportManagerFirstMessage =
    'Talk to Captain Lim to start Task 5.';
const l10T5TaskAlreadyCompletedMessage = 'Level 10 Task 5 already completed.';

const l10T5IntroDialogue = [
  DialogueLine(
    speaker: 'Captain Lim',
    text: 'I closed the program and all my tickets were gone!',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'The program must write them to a file before it closes.',
  ),
  DialogueLine(speaker: 'Captain Lim', text: 'And it does that how?'),
  DialogueLine(
    speaker: 'You',
    text: 'It opens a file, writes every ticket, then closes the file.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'Look at the three steps: open, write, close. One of them is wrong or missing.',
  ),
  DialogueLine(
    speaker: 'Captain Lim',
    text: 'The flight leaves tomorrow. Please hurry.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'I will tap the buggy line, then choose the fix.',
  ),
];
