import 'package:flutter/material.dart';

import '../data/ending_cutscene_data.dart';
import '../data/points_rules.dart';
import '../data/story_progress.dart';
import '../models/player_journey.dart' show formatPlayTime;
import '../services/player_stats_service.dart';

const _font = 'PixelifySans';
const _gold = Color(0xFFFFC933);
const _lavender = Color(0xFFB9A6FF);
const _text = Color(0xFFE7E4F2);
const _panel = Color(0xCC1B0F3D);
const _panelLine = Color(0xFF5B3FA8);

TextStyle _pixel(double size, Color color, {double weight = 500}) => TextStyle(
  fontFamily: _font,
  fontSize: size,
  height: 1.25,
  color: color,
  fontVariations: [FontVariation('wght', weight)],
);

/// "12,345".
String _number(int value) => value.toString().replaceAllMapped(
  RegExp(r'\B(?=(\d{3})+(?!\d))'),
  (_) => ',',
);

/// The last screen of the game, after the ending video: THE END and
/// everything the player did.
class GameResultsFrame extends StatelessWidget {
  const GameResultsFrame({
    super.key,
    required this.name,
    required this.avatar,
    required this.stats,
    required this.onContinue,
  });

  final String name;
  final Widget avatar;

  /// Null while they are being counted (or if they can't be read).
  final PlayerStats? stats;

  /// Null while the game is closing.
  final VoidCallback? onContinue;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: RadialGradient(
        radius: 1.1,
        colors: [Color(0xFF241250), Color(0xFF07041A)],
      ),
    ),
    child: SafeArea(
      child: LayoutBuilder(
        builder: (context, box) {
          final wide = box.maxWidth >= 600;
          final summary = _Summary(
            name: name,
            avatar: avatar,
            stats: stats,
            compact: box.maxHeight < 420,
          );
          final details = stats == null ? null : _Details(stats: stats!);
          final button = _ContinueButton(onPressed: onContinue);
          if (!wide) {
            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        summary,
                        const SizedBox(height: 16),
                        ?details,
                      ],
                    ),
                  ),
                ),
                Padding(padding: const EdgeInsets.all(12), child: button),
              ],
            );
          }
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 5,
                      child: Column(
                        children: [
                          Expanded(
                            child: Center(
                              child: SingleChildScrollView(child: summary),
                            ),
                          ),
                          const SizedBox(height: 10),
                          button,
                        ],
                      ),
                    ),
                    if (details != null) ...[
                      const SizedBox(width: 20),
                      Expanded(
                        flex: 7,
                        child: Center(
                          child: SingleChildScrollView(child: details),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    ),
  );
}

class _ContinueButton extends StatelessWidget {
  const _ContinueButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
    key: const ValueKey('ending-continue'),
    onPressed: onPressed,
    style: FilledButton.styleFrom(
      backgroundColor: _gold,
      foregroundColor: const Color(0xFF150B34),
      minimumSize: const Size(220, 46),
      shape: const RoundedRectangleBorder(),
    ),
    child: Text(
      'BACK TO LOBBY',
      style: _pixel(17, const Color(0xFF150B34), weight: 700),
    ),
  );
}

class _Summary extends StatelessWidget {
  const _Summary({
    required this.name,
    required this.avatar,
    required this.stats,
    required this.compact,
  });

  final String name;
  final Widget avatar;
  final PlayerStats? stats;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final stats = this.stats;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'THE END',
          key: const ValueKey('ending-the-end'),
          style: _pixel(compact ? 36 : 52, _gold, weight: 700).copyWith(
            letterSpacing: 5,
            shadows: const [
              Shadow(color: Color(0xAAFF9A3C), blurRadius: 24),
              Shadow(color: Color(0xFF7A3E00), offset: Offset(0, 4)),
            ],
          ),
        ),
        SizedBox(height: compact ? 8 : 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            avatar,
            const SizedBox(width: 12),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _pixel(20, Colors.white, weight: 700),
                  ),
                  if (stats != null)
                    Text.rich(
                      key: const ValueKey('results-points'),
                      TextSpan(
                        text: _number(stats.points),
                        style: _pixel(compact ? 24 : 28, _gold, weight: 700),
                        children: [
                          TextSpan(
                            text: ' / ${_number(PointsRules.maxPoints)} points',
                            style: _pixel(15, _lavender),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: compact ? 8 : 16),
        Text(
          '"$endingLastWords"',
          textAlign: TextAlign.center,
          style: _pixel(compact ? 15 : 18, _text),
        ),
        const SizedBox(height: 6),
        Text(
          'Thank you for playing CODENECT!',
          textAlign: TextAlign.center,
          style: _pixel(14, _lavender),
        ),
      ],
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.stats});

  final PlayerStats stats;

  @override
  Widget build(BuildContext context) {
    final journey = stats.journey;
    final results = [
      (
        Icons.flag_outlined,
        'Levels finished',
        '${stats.levelsDone.length} / ${storyLevels.length}',
      ),
      (
        Icons.task_alt,
        'Tasks finished',
        '${stats.tasksDone} / ${stats.totalTasks}',
      ),
      (Icons.auto_awesome, 'EXP earned', _number(stats.exp)),
      (Icons.close, 'Wrong answers', _number(stats.wrongAnswers)),
      (Icons.schedule, 'Time played', formatPlayTime(journey.playSeconds)),
      (
        Icons.directions_walk,
        'Distance walked',
        '${_number(journey.tilesWalked)} tiles',
      ),
      (
        Icons.door_front_door_outlined,
        'Doors opened',
        _number(journey.doorsEntered),
      ),
      (
        Icons.chat_bubble_outline,
        'Talks with people',
        _number(journey.peopleTalkedTo),
      ),
    ];
    return DecoratedBox(
      key: const ValueKey('results-details'),
      decoration: BoxDecoration(
        color: _panel,
        border: Border.all(color: _panelLine, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('YOUR RESULTS', style: _pixel(17, _gold, weight: 700)),
            const SizedBox(height: 8),
            LayoutBuilder(
              builder: (context, box) {
                final width = (box.maxWidth - 10) / 2;
                return Wrap(
                  spacing: 10,
                  runSpacing: 7,
                  children: [
                    for (final (icon, label, value) in results)
                      SizedBox(
                        width: width,
                        child: Row(
                          children: [
                            Icon(icon, size: 18, color: _lavender),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                label,
                                style: _pixel(14, _text),
                              ),
                            ),
                            Text(
                              value,
                              style: _pixel(15, Colors.white, weight: 700),
                            ),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 12),
            Text(
              'Points for each level (out of ${PointsRules.levelPoints})',
              style: _pixel(14, _lavender),
            ),
            const SizedBox(height: 6),
            LayoutBuilder(
              builder: (context, box) {
                final width = (box.maxWidth - 4 * 6) / 5;
                return Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final level in storyLevels)
                      Container(
                        width: width,
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2A1A5E),
                          border: Border.all(
                            color: stats.levelPoints(level.number) ==
                                    PointsRules.levelPoints
                                ? _gold
                                : _panelLine,
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Level ${level.number}',
                              style: _pixel(12, _lavender),
                            ),
                            Text(
                              '${stats.levelPoints(level.number)}',
                              style: _pixel(16, Colors.white, weight: 700),
                            ),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
