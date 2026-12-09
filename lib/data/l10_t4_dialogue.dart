import 'l1_t1_dialogue.dart';

const l10T4TalkToAirportManagerHint = 'Talk to Captain Lim to start Task 4';
const l10T4GoToComputerHint =
    'Go to the airport office computer to start Task 4';
const l10T4TaskCompleteHint = 'Level 10 Task 4 complete';
const l10T4TalkToAirportManagerFirstMessage =
    'Talk to Captain Lim to start Task 4.';
const l10T4TaskAlreadyCompletedMessage = 'Level 10 Task 4 already completed.';

const l10T4IntroDialogue = [
  DialogueLine(
    speaker: 'Captain Lim',
    text: 'A passenger cancelled, and I do not want that seat marked as sold.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'The program finds the ticket by its seat and frees it.',
  ),
  DialogueLine(
    speaker: 'Captain Lim',
    text: 'Just like Mrs. Garcia’s returned books?',
  ),
  DialogueLine(speaker: 'You', text: 'The same idea. Change the status back.'),
  DialogueLine(
    speaker: 'Helper Bot',
    text:
        'You did this in the library and in the hotel. The steps are the same: '
        'find, check, change.',
  ),
  DialogueLine(speaker: 'Captain Lim', text: 'Good. Every seat counts.'),
  DialogueLine(speaker: 'You', text: 'Let us build it.'),
];
