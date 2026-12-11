/// The opening narration, spoken to the player by the name they chose.
List<String> introPagesFor(String playerName) {
  final name = playerName.trim();
  final you = name.isEmpty ? 'You are' : '$name, you are';
  return [
    'Welcome to CodeNect.',
    'CodeNect is a game where you learn to code by building real programs in C.',
    '$you a young programmer about to move to a new town, '
        'where people need help that only code can give.',
    'Every challenge is a puzzle. Place the right code, predict the output, or find the bug.',
    'Your journey starts here, in your room. Sit at your computer and finish the C lessons.',
    'When you are ready, the door will open and the bus to town will be waiting.',
  ];
}

/// The narration with no name, as shown before a player is known.
final List<String> introPages = introPagesFor('');

enum IntroDialogueChoiceAction {
  takeTutorial,
  requestSkip,
  confirmSkip,
  goBack,
}

class IntroDialogueChoiceOption {
  const IntroDialogueChoiceOption({
    required this.id,
    required this.label,
    required this.action,
  });

  final String id;
  final String label;
  final IntroDialogueChoiceAction action;
}

class IntroDialogueChoiceStep {
  const IntroDialogueChoiceStep({required this.prompt, required this.options});

  final String prompt;
  final List<IntroDialogueChoiceOption> options;
}

const tutorialChoiceStep = IntroDialogueChoiceStep(
  prompt: 'Do you want to take the tutorial lesson?',
  options: [
    IntroDialogueChoiceOption(
      id: 'take',
      label: 'Take the tutorial',
      action: IntroDialogueChoiceAction.takeTutorial,
    ),
    IntroDialogueChoiceOption(
      id: 'skip',
      label: 'Skip the tutorial',
      action: IntroDialogueChoiceAction.requestSkip,
    ),
  ],
);

const tutorialSkipConfirmationStep = IntroDialogueChoiceStep(
  prompt: 'Skip the lesson? You can still replay it from the computer.',
  options: [
    IntroDialogueChoiceOption(
      id: 'confirm_skip',
      label: 'Yes, skip',
      action: IntroDialogueChoiceAction.confirmSkip,
    ),
    IntroDialogueChoiceOption(
      id: 'go_back',
      label: 'Go back',
      action: IntroDialogueChoiceAction.goBack,
    ),
  ],
);

const tutorialGoToComputerHint = 'Go to the computer';
const tutorialHeadOutHint = 'Head out through the door';
const tutorialExitBlockedMessage = 'Finish the tutorial on the PC first.';
const tutorialComputerMarker = '!';
