class DialogueLine {
  const DialogueLine({required this.speaker, required this.text});

  final String speaker;
  final String text;
}

const l1T1TalkToMiaHint = 'Talk to Mia';
const l1T1GoToComputerHint = 'Go to the computer to start the task';
const l1T1TaskCompleteHint = 'Task complete';
const l1T1TalkToMiaFirstMessage = 'Talk to Mia first.';
const l1T1TaskAlreadyCompletedMessage = 'Task already completed.';
const l1T1ComputerMarker = '!';

const l1T1IntroDialogue = [
  DialogueLine(
    speaker: 'Mia',
    text:
        'Thank goodness you’re here. I write every task on a sticky note, '
        'and then I lose the notes.',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'Hey Mia, you look stressed. What happened?',
  ),
  DialogueLine(
    speaker: 'Mia',
    text:
        'I missed a project deadline yesterday because a note fell behind '
        'my desk!',
  ),
  DialogueLine(
    speaker: 'You',
    text: 'What if a program kept your tasks for you?',
  ),
  DialogueLine(
    speaker: 'Mia',
    text: 'I don’t know how to code. What would it even do?',
  ),
  DialogueLine(speaker: 'You', text: 'You tell me. What do you need?'),
  DialogueLine(
    speaker: 'Mia',
    text: 'Add a task, see my list, and mark a task as done. That’s all.',
  ),
  DialogueLine(
    speaker: 'You',
    text:
        'Three jobs: addTask, viewTasks and completeTask. We list them in a '
        'header file, like the menu board outside a shop.',
  ),
  DialogueLine(
    speaker: 'Helper Bot',
    text:
        'The header only holds the names. The real code goes in the .c file. '
        'We also set MAX_TASKS, so the program knows how many tasks fit.',
  ),
  DialogueLine(speaker: 'Mia', text: 'So I just list the jobs first? Easy.'),
  DialogueLine(speaker: 'You', text: 'Exactly. Let’s build that header.'),
];

const l1T1ClosingDialogue = DialogueLine(
  speaker: 'Mia',
  text: 'The menu board makes sense now. Thanks for helping me get started!',
);
