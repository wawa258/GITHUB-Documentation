import 'l1_t1_dialogue.dart';

const l6T5TalkToClerkHint = 'Talk to Mang Tony to start Task 5';
const l6T5GoToComputerHint =
    'Go to the water district computer to start Task 5';
const l6T5TaskCompleteHint = 'Level 6 Task 5 complete';
const l6T5TalkToClerkFirstMessage = 'Talk to Mang Tony to start Task 5.';
const l6T5TaskAlreadyCompletedMessage = 'Level 6 Task 5 already completed.';

const l6T5IntroDialogue = [
  DialogueLine(speaker: 'Mang Tony', text: 'My clerks are not programmers.'),
  DialogueLine(
    speaker: 'You',
    text:
        'They press 1 to add a customer, 2 to compute a bill and 3 to see '
        'the bills.',
  ),
  DialogueLine(speaker: 'Mang Tony', text: 'And 4 to leave?'),
  DialogueLine(
    speaker: 'You',
    text: 'Yes. The same menu loop you have seen all over town.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'Print the menu, read the choice, call the function, repeat until Exit.',
  ),
  DialogueLine(
    speaker: 'Mang Tony',
    text: 'What if a clerk types a letter instead of a number?',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'That is a good question. For now the menu handles numbers only.',
  ),
  DialogueLine(
    speaker: 'Mang Tony',
    text: 'Then let us finish. Month-end is tomorrow.',
  ),
];
