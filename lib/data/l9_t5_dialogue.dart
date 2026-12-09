import 'l1_t1_dialogue.dart';

const l9T5TalkToDriverHint = 'Talk to Mang Rodel to start Task 5';
const l9T5GoToComputerHint = 'Go to the bus terminal computer to start Task 5';
const l9T5TaskCompleteHint = 'Level 9 Task 5 complete';
const l9T5TalkToDriverFirstMessage = 'Talk to Mang Rodel to start Task 5.';
const l9T5TaskAlreadyCompletedMessage = 'Level 9 Task 5 already completed.';

const l9T5IntroDialogue = [
  DialogueLine(
    speaker: 'Mang Rodel',
    text: 'The ticket seller changes every week.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'The menu is easy: show seats, reserve, cancel, exit.',
  ),
  DialogueLine(
    speaker: 'Mang Rodel',
    text: 'Same as the other systems in town?',
  ),
  DialogueLine(speaker: 'You', text: 'The same menu loop, with seat jobs.'),
  DialogueLine(
    speaker: 'Helper Bot',
    text:
        'You have written this loop eight times. Print the menu, read the '
        'choice, call the function, repeat until Exit.',
  ),
  DialogueLine(speaker: 'Mang Rodel', text: 'Then my bus will leave on time.'),
  DialogueLine(speaker: 'You', text: 'Let us finish it.'),
  DialogueLine(
    speaker: 'Mang Rodel',
    text: 'After this I will take you to the airport. They need you more than I do.',
  ),
];
