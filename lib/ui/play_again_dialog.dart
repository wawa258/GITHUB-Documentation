import 'package:flutter/material.dart';

import '../create_player_screen.dart';

/// What a player who finished the game wants to do next.
enum AfterGameChoice { explore, playAgain, continuePlaying }

/// Asked by "Start adventure" once the game is finished.
///
/// [replayLevel] is the level of a second run already started, or null.
Future<AfterGameChoice?> showPlayAgainDialog(
  BuildContext context, {
  int? replayLevel,
}) => showDialog<AfterGameChoice>(
  context: context,
  builder: (context) => Dialog(
    backgroundColor: cPreviewPanel,
    shape: const RoundedRectangleBorder(
      side: BorderSide(color: cGold, width: 2),
    ),
    insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'You finished the game!',
                    style: inter(19, Colors.white, w: FontWeight.w700, ls: 0),
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, color: cLav),
                ),
              ],
            ),
            Text(
              'What would you like to do now?',
              style: inter(13, cLav, w: FontWeight.w500, ls: 0),
            ),
            const SizedBox(height: 14),
            _Choice(
              key: const ValueKey('after-game-explore'),
              choice: AfterGameChoice.explore,
              icon: Icons.explore_outlined,
              title: 'Walk around the town',
              text: 'No more missions. Every door is open.',
              primary: true,
            ),
            const SizedBox(height: 10),
            if (replayLevel != null) ...[
              _Choice(
                key: const ValueKey('after-game-continue'),
                choice: AfterGameChoice.continuePlaying,
                icon: Icons.play_arrow,
                title: 'Continue my second game',
                text: 'You are on Level $replayLevel.',
              ),
              const SizedBox(height: 10),
            ],
            _Choice(
              key: const ValueKey('after-game-again'),
              choice: AfterGameChoice.playAgain,
              icon: Icons.replay,
              title: replayLevel == null
                  ? 'Play again'
                  : 'Start again from the beginning',
              text: replayLevel == null
                  ? 'Start from the first day. Your points, rank and finished '
                        'levels stay saved.'
                  : 'Your second game is erased. Your points, rank and '
                        'finished levels stay saved.',
            ),
          ],
        ),
      ),
    ),
  ),
);

class _Choice extends StatelessWidget {
  const _Choice({
    super.key,
    required this.choice,
    required this.icon,
    required this.title,
    required this.text,
    this.primary = false,
  });

  final AfterGameChoice choice;
  final IconData icon;
  final String title;
  final String text;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final ink = primary ? cBrown : Colors.white;
    return Material(
      color: primary ? cGold : cPreviewPanel,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: primary ? cGold : cLineHi, width: 1.5),
      ),
      child: InkWell(
        onTap: () => Navigator.of(context).pop(choice),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Icon(icon, color: primary ? cBrown : cGold, size: 26),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: inter(15, ink, w: FontWeight.w700, ls: 0),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      text,
                      style: inter(
                        12,
                        primary ? cBrown : cLav,
                        w: FontWeight.w500,
                        ls: 0,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
