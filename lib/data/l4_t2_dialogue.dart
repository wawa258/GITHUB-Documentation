import 'l1_t1_dialogue.dart';

const l4T2TalkToTeacherHint = 'Talk to Ms. Santos to start Task 2';
const l4T2GoToComputerHint = 'Go to Ms. Santos’s computer to finish Task 2';
const l4T2TaskCompleteHint = 'Level 4 Task 2 complete';
const l4T2TalkToTeacherFirstMessage = 'Talk to Ms. Santos to start Task 2.';
const l4T2TaskAlreadyCompletedMessage = 'Level 4 Task 2 already completed.';

const l4T2IntroDialogue = [
  DialogueLine(
    speaker: 'Ms. Santos',
    text: 'I type three grades, then I sit and wait for my calculator.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'Type them in and the program adds and divides for you.',
  ),
  DialogueLine(speaker: 'Ms. Santos', text: 'Even when a grade is 87.5?'),
  DialogueLine(
    speaker: 'You',
    text:
        'That’s why grades are float, which holds decimals. A whole number '
        'would cut off the .5.',
  ),
  DialogueLine(speaker: 'Ms. Santos', text: 'And reading them?'),
  DialogueLine(speaker: 'You', text: 'scanf with %f, one grade at a time.'),
  DialogueLine(
    speaker: 'Helper Bot',
    text:
        'The average comes from the function we declared. Add the grades, '
        'divide by three, and return the answer.',
  ),
  DialogueLine(
    speaker: 'Ms. Santos',
    text: 'No more calculator. Let’s build it.',
  ),
];
