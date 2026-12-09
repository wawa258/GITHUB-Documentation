import 'l1_t1_dialogue.dart';

const l10T6TalkToAirportManagerHint = 'Talk to Captain Lim to start Task 6';
const l10T6GoToComputerHint =
    'Go to the airport office computer to start Task 6';
const l10T6TaskCompleteHint = 'Level 10 Task 6 complete';
const l10T6TalkToAirportManagerFirstMessage =
    'Talk to Captain Lim to start Task 6.';
const l10T6TaskAlreadyCompletedMessage = 'Level 10 Task 6 already completed.';

const l10T6IntroDialogue = [
  DialogueLine(
    speaker: 'Captain Lim',
    text: 'One last thing. Put it all together so my staff can use it.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'The menu: seat map, book, cancel, save and exit.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text:
        'This is the biggest main.c so far, but it is the same menu loop you '
        'have used ten times.',
  ),
  DialogueLine(
    speaker: 'Captain Lim',
    text: 'From a to-do list to an airport. How did you do it?',
  ),
  DialogueLine(speaker: 'You', text: 'One file at a time.'),
  DialogueLine(speaker: 'Captain Lim', text: 'Then run it!'),
];
