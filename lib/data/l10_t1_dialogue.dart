import 'l1_t1_dialogue.dart';

const l10T1TalkToAirportManagerHint = 'Talk to Captain Lim to start Task 1';
const l10T1GoToComputerHint =
    'Go to the airport office computer to start Task 1';
const l10T1TaskCompleteHint = 'Level 10 Task 1 complete';
const l10T1TalkToAirportManagerFirstMessage =
    'Talk to Captain Lim to start Task 1.';
const l10T1TaskAlreadyCompletedMessage = 'Level 10 Task 1 already completed.';

const l10T1IntroDialogue = [
  DialogueLine(
    speaker: 'Captain Lim',
    text: 'There you are. I have heard what you did for every building in this town.',
  ),
  DialogueLine(speaker: 'You', text: 'Mang Rodel said the airport needs help.'),
  DialogueLine(
    speaker: 'Captain Lim',
    text: 'Our first flight leaves tomorrow, and every ticket is written on paper.',
  ),
  DialogueLine(speaker: 'You', text: 'What does each ticket need?'),
  DialogueLine(
    speaker: 'Captain Lim',
    text: 'The passenger’s name, the seat, the class and the price.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'One box for a ticket, and a grid for the plane’s seats.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text:
        'You used a box at the clinic and a grid on the bus. Now you use both '
        'together.',
  ),
  DialogueLine(
    speaker: 'Captain Lim',
    text: 'And four jobs: show the seats, book, cancel and save.',
  ),
];
