import 'l1_t1_dialogue.dart';

const l2T1TalkToMrCruzHint = 'Talk to Mr. Cruz';
const l2T1GoToComputerHint = 'Go to Mr. Cruz’s computer to start Task 1';
const l2T1TaskCompleteHint = 'Level 2 Task 1 complete';
const l2T1TalkToMrCruzFirstMessage = 'Talk to Mr. Cruz first.';
const l2T1TaskAlreadyCompletedMessage = 'Level 2 Task 1 already completed.';

const l2T1IntroDialogue = [
  DialogueLine(
    speaker: 'Mr. Cruz',
    text:
        'Ah, you must be the young programmer. My attendance sheets disappear '
        'every week.',
  ),
  DialogueLine(speaker: 'You', text: 'Mia told me. What would help you most?'),
  DialogueLine(
    speaker: 'Mr. Cruz',
    text:
        'I need to add my students, mark each one present or absent, and read '
        'a report.',
  ),
  DialogueLine(
    speaker: 'You',
    text:
        'Add Student, Mark Attendance, View Report. We list those three jobs '
        'in the header first.',
  ),
  DialogueLine(
    speaker: 'Mr. Cruz',
    text: 'Do I have to say how many students there are?',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'Yes, a limit. How many are in your biggest class?',
  ),
  DialogueLine(speaker: 'Mr. Cruz', text: 'Forty is the most I have ever had.'),
  DialogueLine(
    speaker: 'You',
    text: 'Then MAX_STUDENTS is 40. Let’s build the header.',
  ),
];
