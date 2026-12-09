import 'l1_t1_dialogue.dart';

const l9FinalTestHint =
    'Talk to Mang Rodel to test your bus seat reservation program';
const l9LevelCompleteHint = 'Level 9 complete';

const l9FinalTestIntroDialogue = [
  DialogueLine(
    speaker: 'Mang Rodel',
    text: 'Reserve a seat, cancel it, and then type row 15 like that silly passenger did.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'The program should handle all three without breaking.',
  ),
  DialogueLine(speaker: 'You', text: 'Let us test it.'),
  DialogueLine(
    speaker: 'Mang Rodel',
    text: 'Row 2, seat 3 first. Then I want to see the map.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'Running the program now. Watch the screen.',
  ),
];

const l9FinaleDialogue = [
  DialogueLine(
    speaker: 'Mang Rodel',
    text: 'Look at the seat map. Everyone knows where to sit, and nobody is arguing.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'Show Seats, Reserve Seat and Cancel Seat keep the map up to date.',
  ),
  DialogueLine(
    speaker: 'Mang Rodel',
    text:
        'When someone cancels, the seat opens up again for the next passenger.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text:
        'Level 9 complete: bus_functions.h, showSeats, reserveSeat, '
        'cancelSeat and main.c are in place.',
  ),
  DialogueLine(
    speaker: 'Mang Rodel',
    text: 'This is the smoothest boarding I have ever seen.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'With the seats on the screen, there is nothing left to fight about.',
  ),
  DialogueLine(
    speaker: 'Mang Rodel',
    text: 'Salamat. The ride will be a happy one today.',
  ),
];
