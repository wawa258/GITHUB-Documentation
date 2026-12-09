import 'l1_t1_dialogue.dart';

const l8T2TalkToReceptionistHint = 'Talk to Ms. Villanueva to start Task 2';
const l8T2GoToComputerHint = 'Go to the reception computer to start Task 2';
const l8T2TaskCompleteHint = 'Level 8 Task 2 complete';
const l8T2TalkToReceptionistFirstMessage =
    'Talk to Ms. Villanueva to start Task 2.';
const l8T2TaskAlreadyCompletedMessage = 'Level 8 Task 2 already completed.';

const l8T2IntroDialogue = [
  DialogueLine(
    speaker: 'Ms. Villanueva',
    text: 'I wrote a guest into room 101 without checking the book.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'The program will check for you. Ask for the room number first.',
  ),
  DialogueLine(speaker: 'Ms. Villanueva', text: 'And if it is free?'),
  DialogueLine(
    speaker: 'You',
    text: 'It marks the room as occupied and saves how many nights.',
  ),
  DialogueLine(speaker: 'Ms. Villanueva', text: 'And if it is not free?'),
  DialogueLine(
    speaker: 'You',
    text: 'It says the room is occupied and asks for another one.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'Check first, change second. You did the same in the library.',
  ),
  DialogueLine(speaker: 'Ms. Villanueva', text: 'No more angry guests, then.'),
];
