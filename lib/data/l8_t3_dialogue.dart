import 'l1_t1_dialogue.dart';

const l8T3TalkToReceptionistHint = 'Talk to Ms. Villanueva to start Task 3';
const l8T3GoToComputerHint = 'Go to the reception computer to start Task 3';
const l8T3TaskCompleteHint = 'Level 8 Task 3 complete';
const l8T3TalkToReceptionistFirstMessage =
    'Talk to Ms. Villanueva to start Task 3.';
const l8T3TaskAlreadyCompletedMessage = 'Level 8 Task 3 already completed.';

const l8T3IntroDialogue = [
  DialogueLine(
    speaker: 'Ms. Villanueva',
    text: 'A guest walks in and I want to answer at once.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'The list shows every room as Available or Occupied.',
  ),
  DialogueLine(speaker: 'Ms. Villanueva', text: 'With the price per night?'),
  DialogueLine(
    speaker: 'You',
    text: 'Yes, the number, the price and the status, one room per line.',
  ),
  DialogueLine(
    speaker: 'Ms. Villanueva',
    text: 'No more flipping through the booking book.',
  ),
  DialogueLine(speaker: 'You', text: 'One look and you know.'),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'Check each room’s occupied mark. 0 and 1 print different words.',
  ),
  DialogueLine(
    speaker: 'Ms. Villanueva',
    text: 'Let us see which rooms are open.',
  ),
];
