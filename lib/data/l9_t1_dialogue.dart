import 'l1_t1_dialogue.dart';

const l9T1TalkToDriverHint = 'Talk to Mang Rodel to start Task 1';
const l9T1GoToComputerHint = 'Go to the bus terminal computer to start Task 1';
const l9T1TaskCompleteHint = 'Level 9 Task 1 complete';
const l9T1TalkToDriverFirstMessage = 'Talk to Mang Rodel to start Task 1.';
const l9T1TaskAlreadyCompletedMessage = 'Level 9 Task 1 already completed.';

const l9T1IntroDialogue = [
  DialogueLine(
    speaker: 'Mang Rodel',
    text: 'Hey there, programmer! Ms. Villanueva says your hotel system is perfect.',
  ),
  DialogueLine(speaker: 'You', text: 'Thank you. What happens on your bus?'),
  DialogueLine(
    speaker: 'Mang Rodel',
    text: 'Before every trip, passengers fight over seats.',
  ),
  DialogueLine(speaker: 'You', text: 'How many seats do you have?'),
  DialogueLine(speaker: 'Mang Rodel', text: 'Ten rows with four seats each.'),
  DialogueLine(
    speaker: 'You',
    text: 'Then we store the size in two names, rows and columns, and make a grid for the seats.',
  ),
  DialogueLine(
    speaker: 'Mang Rodel',
    text: 'A grid, like the seat chart on the ticket?',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text:
        'Exactly. A 2D array is a grid. The header holds the size and the '
        'three function names.',
  ),
];
