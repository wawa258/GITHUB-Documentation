import 'l1_t1_dialogue.dart';

const l10FinalTestHint =
    'Talk to Captain Lim to test your airplane reservation program';
const l10LevelCompleteHint = 'Level 10 complete';

const l10FinalTestIntroDialogue = [
  DialogueLine(
    speaker: 'Captain Lim',
    text: 'Tomorrow, real passengers. Tonight, one full test.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'This is the final program. Test every menu choice, including save.',
  ),
  DialogueLine(speaker: 'You', text: 'Let us test it.'),
  DialogueLine(
    speaker: 'Captain Lim',
    text: 'Book one business and one economy ticket, then cancel one and save the flight.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'Running the program now. Watch the screen.',
  ),
];

const l10FinaleDialogue = [
  DialogueLine(
    speaker: 'Captain Lim',
    text:
        'The seat map is up, the tickets are booked, and the flight is saved. '
        'We are ready for tomorrow.',
  ),
  DialogueLine(
    speaker: 'You',
    text:
        'Show Seat Map, Book Ticket, Cancel Ticket and Save Flight cover '
        'everything a passenger needs.',
  ),
  DialogueLine(
    speaker: 'Captain Lim',
    text:
        'Paper tickets are a thing of the past. The whole airport can trust '
        'this system.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text:
        'Level 10 complete: airplane_functions.h, bookTicket, showSeatMap, '
        'cancelTicket, saveFlight and main.c. This is the final program.',
  ),
  DialogueLine(
    speaker: 'Captain Lim',
    text: 'You started with a header file and ended with a flight. I am very proud of you.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'Thank you, Captain. I learned a lot along the way.',
  ),
  DialogueLine(
    speaker: 'Captain Lim',
    text:
        'Your plane is waiting at the boarding gate. Follow the gold arrows '
        'and walk in when you are ready to fly.',
  ),
];
