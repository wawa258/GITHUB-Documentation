import 'l1_t1_dialogue.dart';

const l7FinalTestHint = 'Talk to Aling Nena to test your inventory program';
const l7LevelCompleteHint = 'Level 7 complete';

const l7FinalTestIntroDialogue = [
  DialogueLine(
    speaker: 'Aling Nena',
    text: 'Soap and sugar just arrived. Let me see if the program can keep up.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'Test a sale, a sale that is too big, and the low-stock alert.',
  ),
  DialogueLine(speaker: 'You', text: 'Let us test it.'),
  DialogueLine(
    speaker: 'Aling Nena',
    text: 'I will sell 5 sugar first. Then I will try to sell 9 more, which I do not have.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text: 'Running the program now. Watch the screen.',
  ),
];

const l7FinaleDialogue = [
  DialogueLine(
    speaker: 'Aling Nena',
    text: 'The program warned me that sugar is running low, before I ran out of it.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'Add Item, View Items, Update Stock and Low-Stock Alert keep watch over your shelves.',
  ),
  DialogueLine(
    speaker: 'Aling Nena',
    text: 'I do not have to count everything by hand anymore, and I will not lose a sale.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text:
        'Level 7 complete: inventory_functions.h, addItem, viewItems, '
        'updateStock, lowStockAlert and main.c are all connected.',
  ),
  DialogueLine(
    speaker: 'Aling Nena',
    text: 'Now I can restock at the right time, not after the customers are gone.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'It watches the numbers so you can run the store.',
  ),
  DialogueLine(
    speaker: 'Aling Nena',
    text: 'Thank you, hijo. Come back and buy something anytime, on the house.',
  ),
];
