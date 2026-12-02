class GameFlowProgress {
  const GameFlowProgress({
    this.tutorialCompleted = false,
    this.busVideoSeen = false,
    this.introDialogueSeen = false,
    this.tutorialChoiceMade = false,
    this.tutorialSkipped = false,
    this.lastMapName,
  });

  static const initial = GameFlowProgress();

  final bool tutorialCompleted;
  final bool busVideoSeen;
  final bool introDialogueSeen;
  final bool tutorialChoiceMade;
  final bool tutorialSkipped;
  final String? lastMapName;

  GameFlowProgress copyWith({
    bool? tutorialCompleted,
    bool? busVideoSeen,
    bool? introDialogueSeen,
    bool? tutorialChoiceMade,
    bool? tutorialSkipped,
    String? lastMapName,
  }) => GameFlowProgress(
    tutorialCompleted: tutorialCompleted ?? this.tutorialCompleted,
    busVideoSeen: busVideoSeen ?? this.busVideoSeen,
    introDialogueSeen: introDialogueSeen ?? this.introDialogueSeen,
    tutorialChoiceMade: tutorialChoiceMade ?? this.tutorialChoiceMade,
    tutorialSkipped: tutorialSkipped ?? this.tutorialSkipped,
    lastMapName: lastMapName ?? this.lastMapName,
  );
}
