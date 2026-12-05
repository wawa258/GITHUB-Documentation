import 'l1_t1_dialogue.dart';

const l2T5GoToComputerHint = 'Go to Mr. Cruz’s computer to start Task 5';
const l2T5TaskCompleteHint = 'Talk to Mr. Cruz to test your system';
const l2LevelCompleteHint = 'Level 2 complete';
const l2T5TalkToMrCruzFirstMessage = 'Talk to Mr. Cruz to start Task 5.';
const l2T5TaskAlreadyCompletedMessage = 'Level 2 Task 5 already completed.';

const l2T5FinalTestDialogue = [
  DialogueLine(
    speaker: 'Mr. Cruz',
    text: 'It looks complete. But what if I press the wrong key again?',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'That is the best test. Try every menu choice, and one wrong letter too.',
  ),
  DialogueLine(speaker: 'You', text: 'Let’s test it.'),
  DialogueLine(
    speaker: 'Mr. Cruz',
    text: 'Three students, and I’ll press X for one of them on purpose.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'Running the program now. Watch the screen.',
  ),
];

const l2T5FinaleDialogue = [
  DialogueLine(
    speaker: 'Mr. Cruz',
    text: 'I marked attendance for the whole class, and the report counted everyone for me.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'Add Student, Mark Attendance and View Report all run from one menu now.',
  ),
  DialogueLine(
    speaker: 'Mr. Cruz',
    text: 'No more lost sheets, and no more counting present students by hand.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'Level 2 complete: attendance_functions.h, addStudent, markAttendance, viewReport and main.c are connected.',
  ),
  DialogueLine(
    speaker: 'Mr. Cruz',
    text: 'When the principal asks how many were present, I can answer in seconds.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'And the records stay in one place, where a breeze can’t blow them away.',
  ),
  DialogueLine(
    speaker: 'Mr. Cruz',
    text: 'Well done. I’m proud of the work you did here.',
  ),
];

const l2T5IntroDialogue = [
  DialogueLine(speaker: 'Mr. Cruz', text: 'I only know how to press numbers.'),
  DialogueLine(
    speaker: 'You',
    text:
        'A menu does exactly that. 1 adds a student, 2 marks attendance, '
        '3 shows the report.',
  ),
  DialogueLine(speaker: 'Mr. Cruz', text: 'And 4 to leave?'),
  DialogueLine(
    speaker: 'You',
    text: 'Yes. It keeps coming back to the menu until you choose 4.',
  ),
  DialogueLine(speaker: 'Mr. Cruz', text: 'Same as Mia’s system?'),
  DialogueLine(speaker: 'You', text: 'The same loop, with your jobs inside.'),
  DialogueLine(
    speaker: 'Helper Bot',
    text:
        'You have built this before. Print the menu, read the choice, call '
        'the function, repeat until Exit.',
  ),
  DialogueLine(
    speaker: 'Mr. Cruz',
    text: 'Then let’s finish it. First period starts soon.',
  ),
];
