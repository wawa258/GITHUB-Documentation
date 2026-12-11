import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';

import '../data/game_hud_strings.dart';
import '../models/task_guide_entry.dart';
import 'hud_widgets.dart';
import 'offline_badge.dart';

/// Top-left gameplay HUD: the player card (avatar, level, task progress and
/// points) and the current quest card.
class GameHud extends StatefulWidget {
  const GameHud({
    super.key,
    required this.score,
    required this.scoreReady,
    required this.avatarImages,
    this.playerName = 'Player',
    this.level,
    this.entries,
    this.objective,
  });

  final ValueListenable<int> score;
  final ValueListenable<bool> scoreReady;
  final ValueListenable<List<ui.Image>?> avatarImages;
  final String playerName;

  /// Curriculum level the player is on (shown in the LV badge).
  final ValueListenable<int>? level;

  /// Tasks for the current place; drive the progress bar and quest card.
  final ValueListenable<List<TaskGuideEntry>>? entries;

  /// Current objective hint shown in the quest card.
  final ValueListenable<String?>? objective;

  @override
  State<GameHud> createState() => _GameHudState();
}

class _GameHudState extends State<GameHud> {
  late int _displayedScore;
  int? _scoreChange;
  int _changeId = 0;
  Timer? _changeTimer;

  @override
  void initState() {
    super.initState();
    _displayedScore = widget.score.value;
    widget.score.addListener(_handleScoreChanged);
  }

  @override
  void didUpdateWidget(covariant GameHud oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.score != widget.score) {
      oldWidget.score.removeListener(_handleScoreChanged);
      _displayedScore = widget.score.value;
      widget.score.addListener(_handleScoreChanged);
    }
  }

  @override
  void dispose() {
    widget.score.removeListener(_handleScoreChanged);
    _changeTimer?.cancel();
    super.dispose();
  }

  void _handleScoreChanged() {
    final nextScore = widget.score.value;
    final difference = nextScore - _displayedScore;
    if (difference == 0) return;
    _changeTimer?.cancel();
    if (!widget.scoreReady.value) {
      setState(() {
        _displayedScore = nextScore;
        _scoreChange = null;
      });
      return;
    }
    setState(() {
      _displayedScore = nextScore;
      _scoreChange = difference;
      _changeId++;
    });
    _changeTimer = Timer(const Duration(milliseconds: 1100), () {
      if (mounted) setState(() => _scoreChange = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final listenables = <Listenable>[
      if (widget.level != null) widget.level!,
      if (widget.entries != null) widget.entries!,
      if (widget.objective != null) widget.objective!,
    ];
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Align(
          alignment: Alignment.topLeft,
          child: ListenableBuilder(
            listenable: Listenable.merge(listenables),
            builder: (context, child) {
              final entries = widget.entries?.value ?? const [];
              final quest = _questText(entries);
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _playerCard(entries),
                      const SizedBox(width: 8),
                      const OfflineBadge(),
                    ],
                  ),
                  if (quest != null) ...[
                    const SizedBox(height: 8),
                    _questCard(quest, entries),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  String? _questText(List<TaskGuideEntry> entries) {
    final objective = widget.objective?.value;
    if (objective != null && objective.trim().isNotEmpty) return objective;
    for (final entry in entries) {
      if (entry.status == TaskGuideStatus.active) return entry.title;
    }
    return null;
  }

  Widget _playerCard(List<TaskGuideEntry> entries) {
    final completed = entries
        .where((entry) => entry.status == TaskGuideStatus.complete)
        .length;
    final progress = entries.isEmpty ? 0.0 : completed / entries.length;
    final level = widget.level?.value ?? 1;
    return Tooltip(
      message: GameHudStrings.profileTooltip,
      child: HudPanel(
        width: 192,
        height: 68,
        padding: const EdgeInsets.fromLTRB(10, 10, 12, 10),
        child: Row(
          children: [
            _avatar(level),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.playerName.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: hudBody(
                      10.5,
                      Colors.white,
                      weight: FontWeight.w700,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _progressBar(progress),
                  const SizedBox(height: 6),
                  _scoreRow(completed, entries.length),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _avatar(int level) => SizedBox(
    width: 46,
    height: 53,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: HudColors.deep,
            border: Border.all(color: HudColors.yellow, width: 2),
          ),
          clipBehavior: Clip.hardEdge,
          child: ValueListenableBuilder<List<ui.Image>?>(
            valueListenable: widget.avatarImages,
            builder: (context, images, child) => images == null
                ? const Icon(Icons.person, color: Colors.white, size: 28)
                : CustomPaint(
                    painter: _CharacterAvatarPainter(images),
                    size: const Size.square(42),
                  ),
          ),
        ),
        Positioned(
          left: 6.5,
          top: 39.5,
          child: Container(
            width: 33,
            height: 13,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: HudColors.yellow,
              border: Border.all(color: HudColors.ink),
            ),
            child: Text('LV $level', style: hudPixel(5.5, HudColors.ink)),
          ),
        ),
      ],
    ),
  );

  Widget _progressBar(double progress) => Container(
    height: 6,
    decoration: BoxDecoration(
      color: HudColors.deep,
      border: Border.all(color: HudColors.deepBorder),
    ),
    child: FractionallySizedBox(
      alignment: Alignment.centerLeft,
      widthFactor: progress.clamp(0.0, 1.0),
      child: const ColoredBox(color: HudColors.yellow),
    ),
  );

  Widget _scoreRow(int completed, int total) => Stack(
    clipBehavior: Clip.none,
    children: [
      Row(
        children: [
          const Icon(Icons.star_rounded, size: 13, color: HudColors.yellow),
          const SizedBox(width: 4),
          TweenAnimationBuilder<int>(
            key: ValueKey(_displayedScore),
            tween: IntTween(
              begin: _scoreChange == null
                  ? _displayedScore
                  : _displayedScore - _scoreChange!,
              end: _displayedScore,
            ),
            duration: const Duration(milliseconds: 450),
            builder: (context, value, child) =>
                Text(_formatScore(value), style: hudPixel(7, HudColors.yellow)),
          ),
          if (total > 0)
            Flexible(
              child: Text(
                '  ·  $completed / $total tasks',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: hudBody(8, HudColors.soft, height: 1),
              ),
            ),
        ],
      ),
      if (_scoreChange case final change?)
        Positioned(
          left: 14,
          top: -15,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, .35),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: Text(
              '${change > 0 ? '+' : ''}$change',
              key: ValueKey(_changeId),
              style:
                  hudBody(
                    11,
                    change > 0
                        ? const Color(0xFF57E389)
                        : const Color(0xFFFF657A),
                    weight: FontWeight.w900,
                  ).copyWith(
                    shadows: const [Shadow(color: Colors.black, blurRadius: 4)],
                  ),
            ),
          ),
        ),
    ],
  );

  Widget _questCard(String quest, List<TaskGuideEntry> entries) {
    final completed = entries
        .where((entry) => entry.status == TaskGuideStatus.complete)
        .length;
    return Container(
      width: 192,
      constraints: const BoxConstraints(minHeight: 46),
      padding: const EdgeInsets.fromLTRB(14, 9, 11, 9),
      decoration: const BoxDecoration(
        color: HudColors.panel,
        border: Border(
          left: BorderSide(color: HudColors.yellow, width: 3),
          top: BorderSide(color: HudColors.panelBorder),
          right: BorderSide(color: HudColors.panelBorder),
          bottom: BorderSide(color: HudColors.panelBorder),
        ),
        boxShadow: [BoxShadow(color: HudColors.shadow, offset: Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('QUEST', style: hudPixel(6.5, HudColors.yellow)),
              ),
              if (entries.isNotEmpty)
                Text(
                  '$completed / ${entries.length}',
                  style: hudPixel(6, HudColors.soft),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            quest,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: hudBody(
              10.5,
              HudColors.text,
              weight: FontWeight.w600,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }

  static String _formatScore(int score) {
    final digits = score.toString();
    final result = StringBuffer();
    for (var index = 0; index < digits.length; index++) {
      if (index > 0 && (digits.length - index) % 3 == 0) {
        result.write(',');
      }
      result.write(digits[index]);
    }
    return result.toString();
  }
}

class _CharacterAvatarPainter extends CustomPainter {
  const _CharacterAvatarPainter(this.images);

  final List<ui.Image> images;

  @override
  void paint(Canvas canvas, Size size) {
    final source = Rect.fromLTWH(32, 0, 32, 24);
    final destination = Rect.fromLTWH(0, 0, size.width, size.height);
    for (final image in images) {
      canvas.drawImageRect(
        image,
        source,
        destination,
        Paint()..filterQuality = FilterQuality.none,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CharacterAvatarPainter oldDelegate) =>
      !identical(oldDelegate.images, images);
}
