import 'l1_t1_dialogue.dart';

const l6FinalTestHint = 'Talk to Mang Tony to test your water billing program';
const l6LevelCompleteHint = 'Level 6 complete';

const l6FinalTestIntroDialogue = [
  DialogueLine(
    speaker: 'Mang Tony',
    text: 'Small, medium and large users. Every rate must come out right.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text:
        'One customer for each tier is the best test. The 25-unit customer '
        'is the one that failed before.',
  ),
  DialogueLine(speaker: 'You', text: 'Let us test it.'),
  DialogueLine(
    speaker: 'Mang Tony',
    text: 'Pedro used 18, Rosa used 8 and Lito used 25.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'Running the program now. Watch the screen.',
  ),
];

const l6FinaleDialogue = [
  DialogueLine(
    speaker: 'Mang Tony',
    text:
        'I entered the usage and the bill came out right away. I did not '
        'compute a single one by hand.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'Add Customer, Compute Bill and View Bills use the same rates every time.',
  ),
  DialogueLine(
    speaker: 'Mang Tony',
    text:
        'No more mixing up the rates. Everyone is charged the correct amount.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text:
        'Level 6 complete: water_functions.h, addCustomer, computeBill, '
        'viewBills and main.c work together.',
  ),
  DialogueLine(
    speaker: 'Mang Tony',
    text: 'The line is moving faster, and the customers are smiling.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'The program does the counting, so you can serve people.',
  ),
  DialogueLine(
    speaker: 'Mang Tony',
    text: 'Salamat. This is a real help to the whole office.',
  ),
];
