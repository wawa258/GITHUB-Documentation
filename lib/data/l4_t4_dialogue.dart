import 'l1_t1_dialogue.dart';

const l4T4TalkToTeacherHint = 'Talk to Ms. Santos to start Task 4';
const l4T4GoToComputerHint = 'Go to Ms. Santos’s computer to finish Task 4';
const l4T4TaskCompleteHint = 'Level 4 Task 4 complete';
const l4T4TalkToTeacherFirstMessage = 'Talk to Ms. Santos to start Task 4.';
const l4T4TaskAlreadyCompletedMessage = 'Level 4 Task 4 already completed.';

const l4T4IntroDialogue = [
  DialogueLine(
    speaker: 'Ms. Santos',
    text: 'The program says the highest is 70, but one student got 95!',
  ),
  DialogueLine(speaker: 'You', text: 'How does it find the highest?'),
  DialogueLine(
    speaker: 'Ms. Santos',
    text: 'I have no idea. I only see the wrong number.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'It starts with the first grade as the highest, then checks every other grade.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'Whenever it finds a bigger grade, it must replace the highest.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text:
        'The idea is right. Look closely at the comparison. One wrong sign '
        'and it never updates.',
  ),
  DialogueLine(
    speaker: 'Ms. Santos',
    text: 'I can’t hand in wrong numbers. Please find it.',
  ),
];
