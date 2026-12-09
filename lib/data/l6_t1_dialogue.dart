import 'l1_t1_dialogue.dart';

const l6T1TalkToClerkHint = 'Talk to Mang Tony to start Task 1';
const l6T1GoToComputerHint =
    'Go to the water district computer to start Task 1';
const l6T1TaskCompleteHint = 'Level 6 Task 1 complete';
const l6T1TalkToClerkFirstMessage = 'Talk to Mang Tony to start Task 1.';
const l6T1TaskAlreadyCompletedMessage = 'Level 6 Task 1 already completed.';

const l6T1IntroDialogue = [
  DialogueLine(
    speaker: 'Mang Tony',
    text: 'Good day! Mrs. Garcia says you can fix problems with a computer.',
  ),
  DialogueLine(speaker: 'You', text: 'I will try. What is the problem?'),
  DialogueLine(
    speaker: 'Mang Tony',
    text:
        'Every month I compute a bill for each customer, and the rates change '
        'every year.',
  ),
  DialogueLine(
    speaker: 'You',
    text:
        'Then we keep each price in one named place at the top of the program.',
  ),
  DialogueLine(
    speaker: 'Mang Tony',
    text: 'So when a price changes, I change one line?',
  ),
  DialogueLine(speaker: 'You', text: 'One line. Nothing else has to change.'),
  DialogueLine(
    speaker: 'Helper Bot',
    text:
        'Those named prices are constants. We also add a struct for the '
        'customer, with the name, readings and bill.',
  ),
  DialogueLine(speaker: 'Mang Tony', text: 'Wonderful. Let us write it down.'),
];
