import 'l1_t1_dialogue.dart';

const l8FinalTestHint =
    'Talk to Ms. Villanueva to test your hotel reservation program';
const l8LevelCompleteHint = 'Level 8 complete';

const l8FinalTestIntroDialogue = [
  DialogueLine(
    speaker: 'Ms. Villanueva',
    text: 'Last night two guests got room 101. This time I will try to do it again.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'A good test tries to break the system. Reserve it twice, then check out.',
  ),
  DialogueLine(speaker: 'You', text: 'Let us test it.'),
  DialogueLine(
    speaker: 'Ms. Villanueva',
    text: 'First guest stays 3 nights. Then I will try to give the same room to someone else.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'Running the program now. Watch the screen.',
  ),
];

const l8FinaleDialogue = [
  DialogueLine(
    speaker: 'Ms. Villanueva',
    text:
        'I reserved a room and the program marked it taken. The next guest got '
        'a different room, with no double booking.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'View Rooms, Reserve Room and Check Out always show the true status.',
  ),
  DialogueLine(
    speaker: 'Ms. Villanueva',
    text: 'No more angry guests at the desk. Everyone knows which room is theirs.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text:
        'Level 8 complete: hotel_functions.h, reserveRoom, viewRooms, '
        'checkOut and main.c work as one system.',
  ),
  DialogueLine(
    speaker: 'Ms. Villanueva',
    text: 'The front desk is calm, and the guests are happy.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'When a guest checks out, the room is free again right away.',
  ),
  DialogueLine(
    speaker: 'Ms. Villanueva',
    text: 'Thank you. You made my job so much easier.',
  ),
];
