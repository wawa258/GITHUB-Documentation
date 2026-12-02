import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';

import '../data/game_hud_strings.dart';

class GameHud extends StatefulWidget {
  const GameHud({
    super.key,
    required this.score,
    required this.scoreReady,
    required this.avatarImages,
    required this.hint,
  });

  final ValueListenable<int> score;
  final ValueListenable<bool> scoreReady;
  final ValueListenable<List<ui.Image>?> avatarImages;
  final ValueListenable<String?> hint;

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
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
        child: Row(
          children: [
            Tooltip(
              message: GameHudStrings.profileTooltip,
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: const Color(0xFF0D0620),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFF8F6BFF), width: 2),
                ),
                clipBehavior: Clip.antiAlias,
                child: ValueListenableBuilder<List<ui.Image>?>(
                  valueListenable: widget.avatarImages,
                  builder: (context, images, child) => images == null
                      ? const Icon(Icons.person, color: Colors.white, size: 32)
                      : CustomPaint(
                          painter: _CharacterAvatarPainter(images),
                          size: const Size.square(52),
                        ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              height: 42,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xEE0D0620),
                      border: Border.all(
                        color: const Color(0xFF8F6BFF),
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.stars_rounded,
                            color: Color(0xFFFFC933),
                            size: 20,
                          ),
                          const SizedBox(width: 5),
                          TweenAnimationBuilder<int>(
                            key: ValueKey(_displayedScore),
                            tween: IntTween(
                              begin: _scoreChange == null
                                  ? _displayedScore
                                  : _displayedScore - _scoreChange!,
                              end: _displayedScore,
                            ),
                            duration: const Duration(milliseconds: 450),
                            builder: (context, value, child) => Text(
                              _formatScore(value),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                                fontFeatures: [ui.FontFeature.tabularFigures()],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_scoreChange case final change?)
                    Positioned(
                      right: 0,
                      top: -19,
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
                          style: TextStyle(
                            color: change > 0
                                ? const Color(0xFF57E389)
                                : const Color(0xFFFF657A),
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            shadows: const [
                              Shadow(color: Colors.black, blurRadius: 4),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ValueListenableBuilder<String?>(
                valueListenable: widget.hint,
                builder: (context, hint, child) => hint == null
                    ? const SizedBox.shrink()
                    : Align(
                        alignment: Alignment.topCenter,
                        child: DecoratedBox(
                          decoration: const BoxDecoration(
                            color: Color(0xDD120A26),
                            border: Border.fromBorderSide(
                              BorderSide(color: Color(0xFF8F6BFF)),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            child: Text(
                              hint,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
              ),
            ),
          ],
        ),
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
