import 'l1_t1_dialogue.dart';

const l1T5TalkToMiaHint = 'Talk to Mia';
const l1T5GoToComputerHint = 'Go to the computer to start Task 5';
const l1T5TaskCompleteHint = 'Talk to Mia to test your system';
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

const l1T5FinalTestDialogue = [
  DialogueLine(
    speaker: 'Mia',
    text: 'It’s all built. But will it really keep my tasks?',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'One last step for every system: test each menu choice, one by one.',
  ),
  DialogueLine(speaker: 'You', text: 'Let’s test it.'),
  DialogueLine(
    speaker: 'Mia',
    text: 'Okay! I’ll add three tasks, tick one off and look at my list.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'Running the program now. Watch the screen.',
  ),
];

const l1T5FinaleDialogue = [
  DialogueLine(
    speaker: 'Mia',
    text: 'I added three tasks, and the program kept all of them. Nothing fell behind my desk!',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'It saves your tasks, shows your list and ticks off the ones you finish.',
  ),
  DialogueLine(
    speaker: 'Mia',
    text: 'And the menu brings me back every time, so I can use it all day.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'Level 1 complete: the header, addTask, viewTasks, completeTask and main.c now work together.',
  ),
  DialogueLine(
    speaker: 'Mia',
    text: 'I’m adding every deadline for this month tonight. No more missed projects.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'Good. Now you can write your plans down and stop worrying about losing them.',
  ),
  DialogueLine(
    speaker: 'Mia',
    text: 'Thank you. I’m throwing away the sticky notes!',
  ),
];
