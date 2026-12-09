import 'l1_t1_dialogue.dart';

const l10T3TalkToAirportManagerHint = 'Talk to Captain Lim to start Task 3';
const l10T3GoToComputerHint =
    'Go to the airport office computer to start Task 3';
const l10T3TaskCompleteHint = 'Level 10 Task 3 complete';
const l10T3TalkToAirportManagerFirstMessage =
    'Talk to Captain Lim to start Task 3.';
const l10T3TaskAlreadyCompletedMessage = 'Level 10 Task 3 already completed.';

const l10T3IntroDialogue = [
  DialogueLine(
    speaker: 'Captain Lim',
    text: 'The crew needs to see the plane at a glance.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'The map prints each row, with X for sold seats and a dot for free ones.',
  ),
  DialogueLine(speaker: 'Captain Lim', text: 'The same as the bus?'),
  DialogueLine(speaker: 'You', text: 'The same loops, but a bigger plane.'),
  DialogueLine(
    speaker: 'Helper Bot',
    text:
        'A loop inside a loop. The outer loop picks the row and the inner '
        'loop prints each seat.',
  ),
  DialogueLine(speaker: 'Captain Lim', text: 'And the rows are labeled?'),
  DialogueLine(
    speaker: 'You',
    text:
        'Yes, so the crew can read them quickly. What will the map look like?',
  ),
];
