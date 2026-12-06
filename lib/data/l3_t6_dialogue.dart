import 'l1_t1_dialogue.dart';

const l3T6TalkToDoctorHint = 'Talk to Dr. Reyes to start Task 6';
const l3T6GoToComputerHint = 'Go to the clinic computer to start Task 6';
const l3T6TalkToDoctorFirstMessage = 'Talk to Dr. Reyes to start Task 6.';
const l3T6TaskAlreadyCompletedMessage = 'Level 3 Task 6 already completed.';

const l3T6IntroDialogue = [
  DialogueLine(
    speaker: 'Dr. Reyes',
    text: 'My assistant must run this by herself.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'The menu has five choices: book, view, search, cancel and exit.',
  ),
  DialogueLine(
    speaker: 'Dr. Reyes',
    text: 'And it comes back to the menu after each one?',
  ),
  DialogueLine(speaker: 'You', text: 'Every time, until she chooses Exit.'),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'Five choices means five cases in the switch. Don’t forget invalid numbers.',
  ),
  DialogueLine(speaker: 'Dr. Reyes', text: 'What happens if she types 9?'),
  DialogueLine(
    speaker: 'You',
    text: 'It prints “Invalid choice” and shows the menu again.',
  ),
  DialogueLine(
    speaker: 'Dr. Reyes',
    text: 'Then the notebook can retire. Let’s finish it.',
  ),
];
