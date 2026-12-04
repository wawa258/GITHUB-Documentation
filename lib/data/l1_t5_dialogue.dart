import 'l1_t1_dialogue.dart';

const l1T5TalkToMiaHint = 'Talk to Mia';
const l1T5GoToComputerHint = 'Go to the computer to start Task 5';
const l1T5TaskCompleteHint = 'Task 5 complete';
const l1T5TalkToMiaFirstMessage = 'Talk to Mia to start Task 5.';
const l1T5TaskAlreadyCompletedMessage = 'Task 5 already completed.';

const l1T5IntroDialogue = [
  DialogueLine(
    speaker: 'Mia',
    text: 'Everything works, but how do I choose what to do?',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'With a menu. It shows the choices, waits for your number, then does the job.',
  ),
  DialogueLine(speaker: 'Mia', text: 'And when the job is done?'),
  DialogueLine(
    speaker: 'You',
    text: 'It shows the menu again, until you pick Exit.',
  ),
  DialogueLine(
    speaker: 'Mia',
    text: 'So I can use it all day without restarting?',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'That’s the plan. main.c is the file that ties everything together.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text:
        'Pieces to place: print the menu, read the choice, call the function, '
        'repeat until Exit.',
  ),
  DialogueLine(
    speaker: 'Mia',
    text: 'Then let’s finish it. I have a lot of tasks to add!',
  ),
];

const l1T5ClosingDialogue = DialogueLine(
  speaker: 'Mia',
  text: 'Now I can run my task list from one menu and keep using it until I exit!',
);
