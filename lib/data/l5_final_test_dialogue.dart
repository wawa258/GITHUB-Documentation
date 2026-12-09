import 'l1_t1_dialogue.dart';

const l5FinalTestHint = 'Talk to Mrs. Garcia to test your library program';
const l5LevelCompleteHint = 'Level 5 complete';

const l5FinalTestIntroDialogue = [
  DialogueLine(
    speaker: 'Mrs. Garcia',
    text: 'Two books, two students, and no index cards. Let us see if it holds up.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'Test the whole trip of a book: add, borrow, borrow again, return.',
  ),
  DialogueLine(speaker: 'You', text: 'Let us test it.'),
  DialogueLine(
    speaker: 'Mrs. Garcia',
    text: 'If two students ask for the same book, only one may leave with it.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'Running the program now. Watch the screen.',
  ),
];

const l5FinaleDialogue = [
  DialogueLine(
    speaker: 'Mrs. Garcia',
    text:
        'A student borrowed a book, another returned one, and the list updated '
        'both times.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'Add Book, View Books, Borrow and Return keep track of every title.',
  ),
  DialogueLine(
    speaker: 'Mrs. Garcia',
    text:
        'Now I can see at a glance which books are out. No more searching '
        'through index cards.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text:
        'Level 5 complete: library_functions.h, addBook, viewBooks, '
        'borrowBook, returnBook and main.c are all in place.',
  ),
  DialogueLine(
    speaker: 'Mrs. Garcia',
    text: 'Students will have a harder time forgetting what they borrowed.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'And you will always know where each book is.',
  ),
  DialogueLine(
    speaker: 'Mrs. Garcia',
    text: 'Thank you, dear. The library feels organized again.',
  ),
];
