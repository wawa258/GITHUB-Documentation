import 'l1_t1_dialogue.dart';

const l8T1TalkToReceptionistHint = 'Talk to Ms. Villanueva to start Task 1';
const l8T1GoToComputerHint = 'Go to the reception computer to start Task 1';
const l8T1TaskCompleteHint = 'Level 8 Task 1 complete';
const l8T1TalkToReceptionistFirstMessage =
    'Talk to Ms. Villanueva to start Task 1.';
const l8T1TaskAlreadyCompletedMessage = 'Level 8 Task 1 already completed.';

const l8T1IntroDialogue = [
  DialogueLine(
    speaker: 'Ms. Villanueva',
    text:
        'Aling Nena says you can fix any problem with a computer. Please, help me. '
        'Two guests were given room 101 last night!',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'That sounds stressful. How do you track the rooms now?',
  ),
  DialogueLine(
    speaker: 'Ms. Villanueva',
    text: 'In a booking book. Half of it is crossed out.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'What do you need to know about every room?',
  ),
  DialogueLine(
    speaker: 'Ms. Villanueva',
    text: 'The number, the price per night, and whether it is taken.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'One box per room, with an occupied mark that is 0 or 1.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text:
        'And three jobs: view the rooms, reserve one, check out. We list them '
        'in the header.',
  ),
  DialogueLine(
    speaker: 'Ms. Villanueva',
    text: 'Let us do it before tonight’s guests arrive.',
  ),
];
