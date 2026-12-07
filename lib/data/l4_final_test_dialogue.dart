import 'l1_t1_dialogue.dart';

const l4FinalTestHint = 'Talk to Ms. Santos to test your grading program';
const l4LevelCompleteHint = 'Level 4 complete';

const l4FinalTestIntroDialogue = [
  DialogueLine(
    speaker: 'Ms. Santos',
    text:
        'Let’s use two students I already worked out by hand: Ana is 85 and '
        'Ben is 75.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'Good idea. If the program matches your numbers, you can trust it.',
  ),
  DialogueLine(speaker: 'You', text: 'Let’s test it.'),
  DialogueLine(
    speaker: 'Ms. Santos',
    text: 'Add the grades, view them, then show the class summary.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'Running the program now. Watch the screen.',
  ),
];

const l4FinaleDialogue = [
  DialogueLine(
    speaker: 'Ms. Santos',
    text:
        'The program averaged every student’s grades and showed the class '
        'summary. I didn’t touch my calculator.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'Add Grades, View Grades and Class Summary do all the counting for you.',
  ),
  DialogueLine(
    speaker: 'Ms. Santos',
    text: 'The mistakes that used to slip in are gone. The numbers are right every time.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text:
        'Level 4 complete: grade_functions.h, addGrades, viewGrades, '
        'showSummary and main.c now run as one system.',
  ),
  DialogueLine(
    speaker: 'Ms. Santos',
    text: 'My students will get their results sooner, and I’ll sleep better.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'It does the math the same way every time, so you can trust it.',
  ),
  DialogueLine(speaker: 'Ms. Santos', text: 'Thank you. That was a big help.'),
];
