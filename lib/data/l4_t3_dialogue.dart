import 'l1_t1_dialogue.dart';

const l4T3TalkToTeacherHint = 'Talk to Ms. Santos to start Task 3';
const l4T3GoToComputerHint = 'Go to Ms. Santos’s computer to finish Task 3';
const l4T3TaskCompleteHint = 'Level 4 Task 3 complete';
const l4T3TalkToTeacherFirstMessage = 'Talk to Ms. Santos to start Task 3.';
const l4T3TaskAlreadyCompletedMessage = 'Level 4 Task 3 already completed.';

const l4T3IntroDialogue = [
  DialogueLine(
    speaker: 'Ms. Santos',
    text: 'Parents want to see 88.33, not 88.3333333.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'We print averages with two decimal places using %.2f.',
  ),
  DialogueLine(
    speaker: 'Ms. Santos',
    text: 'And every student on their own line?',
  ),
  DialogueLine(
    speaker: 'You',
    text:
        'A loop prints one student per line, with the name, the grades and '
        'the average.',
  ),
  DialogueLine(
    speaker: 'Ms. Santos',
    text: 'So what happens when an average is exactly 90?',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'It prints 90.00. That is what %.2f does.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'Read the print line slowly. The format decides how many decimals appear.',
  ),
  DialogueLine(
    speaker: 'Ms. Santos',
    text: 'I’m curious what the table looks like.',
  ),
];
