import 'l1_t1_dialogue.dart';

const l10T2TalkToAirportManagerHint = 'Talk to Captain Lim to start Task 2';
const l10T2GoToComputerHint =
    'Go to the airport office computer to start Task 2';
const l10T2TaskCompleteHint = 'Level 10 Task 2 complete';
const l10T2TalkToAirportManagerFirstMessage =
    'Talk to Captain Lim to start Task 2.';
const l10T2TaskAlreadyCompletedMessage = 'Level 10 Task 2 already completed.';

const l10T2IntroDialogue = [
  DialogueLine(
    speaker: 'Captain Lim',
    text: 'Business class passengers pay more than economy.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'The program asks for the name, the seat and the class, then sets the price.',
  ),
  DialogueLine(speaker: 'Captain Lim', text: 'How does it know the price?'),
  DialogueLine(
    speaker: 'You',
    text: 'An if checks the class. Business gets one price and economy gets another.',
  ),
  DialogueLine(speaker: 'Captain Lim', text: 'And it marks the seat as taken?'),
  DialogueLine(speaker: 'You', text: 'Yes, so nobody can book it twice.'),
  DialogueLine(
    speaker: 'Helper Bot',
    text:
        'Pieces to place: read the details, choose the price, save the ticket, '
        'mark the seat.',
  ),
  DialogueLine(
    speaker: 'Captain Lim',
    text: 'Let us book the first passenger.',
  ),
];
