import 'l1_t1_dialogue.dart';

const l2T3GoToComputerHint = 'Go to Mr. Cruz’s computer to start Task 3';
const l2T3TaskCompleteHint = 'Level 2 Task 3 complete';
const l2T3TalkToMrCruzFirstMessage = 'Talk to Mr. Cruz to start Task 3.';
const l2T3TaskAlreadyCompletedMessage = 'Level 2 Task 3 already completed.';

const l2T3IntroDialogue = [
  DialogueLine(
    speaker: 'Mr. Cruz',
    text: 'Every afternoon the principal asks me how many were present.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'The report lists each student with a P or an A and counts the Ps.',
  ),
  DialogueLine(
    speaker: 'Mr. Cruz',
    text: 'So I don’t have to count on my fingers?',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'No. A loop visits every student and adds one to a counter for every P.',
  ),
  DialogueLine(
    speaker: 'Mr. Cruz',
    text: 'And at the end it prints the total?',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'Yes. Here’s the code. What will the screen show?',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'Follow the loop and keep count of the present students.',
  ),
  DialogueLine(speaker: 'Mr. Cruz', text: 'I hope the answer is not zero!'),
];
