import 'l1_t1_dialogue.dart';

const l4T1TalkToTeacherHint = 'Talk to Ms. Santos to start Task 1';
const l4T1GoToComputerHint = 'Go to Ms. Santos’s computer to start Task 1';
const l4T1TaskCompleteHint = 'Level 4 Task 1 complete';
const l4T1TalkToTeacherFirstMessage = 'Talk to Ms. Santos to start Task 1.';
const l4T1TaskAlreadyCompletedMessage = 'Level 4 Task 1 already completed.';

const l4T1IntroDialogue = [
  DialogueLine(
    speaker: 'Ms. Santos',
    text: 'Dr. Reyes says you fixed his clinic. Can you fix my grading?',
  ),
  DialogueLine(speaker: 'You', text: 'Gladly. What is the hardest part?'),
  DialogueLine(
    speaker: 'Ms. Santos',
    text:
        'Every grading period I add three grades per student and divide by '
        'three on a calculator.',
  ),
  DialogueLine(
    speaker: 'You',
    text:
        'So each student needs a name, three grades and an average, all in '
        'one place.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text:
        'Another struct, like at the clinic. We also declare a function that '
        'works out the average and hands the answer back.',
  ),
  DialogueLine(
    speaker: 'Ms. Santos',
    text: 'A function that gives me an answer? Like a calculator.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'Exactly like a calculator. Let’s write the header.',
  ),
];
