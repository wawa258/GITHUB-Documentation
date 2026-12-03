import 'l1_t1_dialogue.dart';

const l1T2TalkToMiaHint = 'Talk to Mia';
const l1T2GoToComputerHint = 'Go to the computer to start Task 2';
const l1T2TaskCompleteHint = 'Task 2 complete';
const l1T2TalkToMiaFirstMessage = 'Talk to Mia to start Task 2.';
const l1T2TaskAlreadyCompletedMessage = 'Task 2 already completed.';

const l1T2IntroDialogue = [
  DialogueLine(
    speaker: 'Mia',
    text: 'The header file is ready. Now we need the real code for addTask().',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'We can check the list capacity, read a full line, and save it.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text:
        'Use fgets so task names can contain spaces. Remove its newline, '
        'mark the task as not done, then increase taskCount.',
  ),
  DialogueLine(
    speaker: 'Mia',
    text: 'Great! Let’s add that function to task_functions.c.',
  ),
];

const l1T2ClosingDialogue = DialogueLine(
  speaker: 'Mia',
  text: 'addTask works! My task list can finally keep the whole task name.',
);
