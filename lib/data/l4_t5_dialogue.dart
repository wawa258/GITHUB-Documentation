import 'l1_t1_dialogue.dart';

const l4T5TalkToTeacherHint = 'Talk to Ms. Santos to start Task 5';
const l4T5GoToComputerHint = 'Go to Ms. Santos’s computer to finish Task 5';
const l4T5TaskCompleteHint = 'Level 4 Task 5 complete';
const l4T5TalkToTeacherFirstMessage = 'Talk to Ms. Santos to start Task 5.';
const l4T5TaskAlreadyCompletedMessage = 'Level 4 Task 5 already completed.';

const l4T5IntroDialogue = [
  DialogueLine(
    speaker: 'Ms. Santos',
    text: 'I want to add, view and summarize without thinking about code.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'The menu has four choices. You press a number and it works.',
  ),
  DialogueLine(
    speaker: 'Ms. Santos',
    text: 'The same kind of menu as Mr. Cruz?',
  ),
  DialogueLine(speaker: 'You', text: 'The same loop, with your jobs inside.'),
  DialogueLine(
    speaker: 'Helper Bot',
    text:
        'Print the menu, read the choice, call the matching function. Repeat '
        'until Exit.',
  ),
  DialogueLine(speaker: 'Ms. Santos', text: 'And for any wrong number?'),
  DialogueLine(speaker: 'You', text: 'The default case says invalid choice.'),
  DialogueLine(
    speaker: 'Ms. Santos',
    text: 'Then let’s finish. Report cards are due Friday!',
  ),
];
