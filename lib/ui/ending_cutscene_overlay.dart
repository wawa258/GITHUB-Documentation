import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../data/ending_cutscene_data.dart';
import '../services/player_stats_service.dart';
import 'game_results_frame.dart';
import 'map_transition_overlay.dart' show FullScreenVideo;

/// The font of the ending captions (bundled: assets/fonts/PixelifySans.ttf).
const endingFontFamily = 'PixelifySans';

/// The ending cutscene: the airplane video with the player's character
/// talking on top of it, then "The End" with all of the player's results.
class EndingCutsceneOverlay extends StatefulWidget {
  const EndingCutsceneOverlay({
    super.key,
    required this.playerName,
    required this.avatarImages,
    required this.onFinished,
    this.onEnding,
    this.pauseMenuOpen,
    this.videoPath = endingVideoPath,
  });

  final String playerName;

  /// The player's character (body, hair...) as drawn in the HUD.
  final ValueListenable<List<ui.Image>?> avatarImages;

  /// Called once when the video is over or skipped, before the player can
  /// leave: saves the ending and returns their results to show.
  final Future<PlayerStats?> Function()? onEnding;

  /// Called when the player leaves the results.
  final Future<void> Function() onFinished;
  final ValueListenable<bool>? pauseMenuOpen;
  final String videoPath;

  @override
  State<EndingCutsceneOverlay> createState() => _EndingCutsceneOverlayState();
}

class _EndingCutsceneOverlayState extends State<EndingCutsceneOverlay>
    with SingleTickerProviderStateMixin {
  VideoPlayerController? _controller;
  late final Ticker _ticker;
  bool _ready = false;
  bool _showEndCard = false;
  PlayerStats? _results;

  /// The ending is being saved: leaving waits for it.
  Future<void>? _saving;
  bool _leaving = false;

  /// The video position, estimated between the player's (coarse) updates
  /// so the captions type smoothly.
  Duration _position = Duration.zero;
  Duration _reported = Duration.zero;
  DateTime _reportedAt = DateTime.now();

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick)..start();
    widget.pauseMenuOpen?.addListener(_pauseChanged);
    final controller = VideoPlayerController.asset(widget.videoPath);
    _controller = controller;
    controller.addListener(_videoChanged);
    unawaited(_start(controller));
  }

  Future<void> _start(VideoPlayerController controller) async {
    try {
      await controller.initialize();
      await controller.setLooping(false);
      if (!mounted) return;
      setState(() => _ready = true);
      if (!(widget.pauseMenuOpen?.value ?? false)) await controller.play();
    } on Object catch (error) {
      debugPrint('Ending video unavailable: $error');
      // No video (e.g. tests): go straight to the end card.
      if (mounted) _finishVideo();
    }
  }

  void _videoChanged() {
    final value = _controller?.value;
    if (value == null) return;
    _reported = value.position;
    _reportedAt = DateTime.now();
    if (value.isCompleted) _finishVideo();
  }

  void _pauseChanged() {
    final controller = _controller;
    if (controller == null || !_ready || _showEndCard) return;
    if (widget.pauseMenuOpen?.value ?? false) {
      unawaited(controller.pause());
    } else {
      unawaited(controller.play());
    }
  }

  void _tick(Duration _) {
    final controller = _controller;
    if (controller == null || !_ready || _showEndCard) return;
    var position = _reported;
    if (controller.value.isPlaying) {
      position += DateTime.now().difference(_reportedAt);
    }
    final duration = controller.value.duration;
    if (duration > Duration.zero && position > duration) position = duration;
    if (position != _position) setState(() => _position = position);
  }

  void _finishVideo() {
    if (_showEndCard) return;
    setState(() => _showEndCard = true);
    _saving = _loadResults();
    final controller = _controller;
    if (controller != null && _ready) unawaited(controller.pause());
  }

  Future<void> _loadResults() async {
    try {
      final results = await widget.onEnding?.call();
      if (mounted && results != null) setState(() => _results = results);
    } on Object catch (error) {
      debugPrint('Could not show the results: $error');
    }
  }

  Future<void> _continue() async {
    if (_leaving) return;
    setState(() => _leaving = true);
    await _saving;
    await widget.onFinished();
  }

  @override
  void dispose() {
    _ticker.dispose();
    widget.pauseMenuOpen?.removeListener(_pauseChanged);
    final controller = _controller;
    _controller = null;
    if (controller != null) {
      controller.removeListener(_videoChanged);
      unawaited(controller.dispose());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final caption = _showEndCard ? null : endingCaptionAt(_position);
    return Focus(
      autofocus: true,
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent &&
            (event.logicalKey == LogicalKeyboardKey.enter ||
                event.logicalKey == LogicalKeyboardKey.space)) {
          if (_showEndCard) {
            unawaited(_continue());
          } else {
            _finishVideo();
          }
        }
        return KeyEventResult.handled;
      },
      child: Material(
        color: Colors.black,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (_ready && controller != null && !_showEndCard)
              FullScreenVideo(controller: controller),
            if (!_showEndCard)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 350),
                      child: caption == null
                          ? const SizedBox(key: ValueKey('no-caption'))
                          : EndingCaptionBox(
                              key: ValueKey(caption.text),
                              name: widget.playerName,
                              text: endingTypedText(caption, _position),
                              fullText: caption.text,
                              avatarImages: widget.avatarImages,
                            ),
                    ),
                  ),
                ),
              ),
            if (!_showEndCard)
              Positioned(
                right: 0,
                bottom: 0,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: TextButton(
                      key: const ValueKey('ending-skip'),
                      onPressed: _finishVideo,
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: Colors.black54,
                      ),
                      child: const Text(
                        'Skip  >>',
                        style: TextStyle(
                          fontFamily: endingFontFamily,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            if (_showEndCard)
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOut,
                builder: (context, opacity, child) =>
                    Opacity(opacity: opacity, child: child),
                child: GameResultsFrame(
                  name: widget.playerName,
                  avatar: _Avatar(images: widget.avatarImages, size: 60),
                  stats: _results,
                  onContinue: _leaving ? null : _continue,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

const _gold = Color(0xFFFFC933);
const _lavender = Color(0xFFB9A6FF);

/// The player's character, name and words at the top of the ending video.
class EndingCaptionBox extends StatelessWidget {
  const EndingCaptionBox({
    super.key,
    required this.name,
    required this.text,
    required this.fullText,
    required this.avatarImages,
  });

  final String name;
  final String text;

  /// The whole line: the box is sized for it so it doesn't grow as it types.
  final String fullText;
  final ValueListenable<List<ui.Image>?> avatarImages;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 640;
    final textStyle = TextStyle(
      fontFamily: endingFontFamily,
      fontSize: compact ? 17 : 22,
      height: 1.35,
      color: Colors.white,
      fontVariations: const [FontVariation('wght', 500)],
      shadows: const [
        Shadow(color: Color(0xCC000000), offset: Offset(0, 2), blurRadius: 2),
        Shadow(color: Color(0x668F6BFF), blurRadius: 12),
      ],
    );
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 860),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xE6140A2E), Color(0xD91F1046)],
            ),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: const Color(0xFF8F6BFF), width: 2),
            boxShadow: const [
              BoxShadow(color: Color(0x88000000), blurRadius: 16),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(compact ? 10 : 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Avatar(images: avatarImages, size: compact ? 52 : 66),
                SizedBox(width: compact ? 10 : 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        name.toUpperCase(),
                        style: TextStyle(
                          fontFamily: endingFontFamily,
                          fontSize: compact ? 14 : 16,
                          letterSpacing: 1.5,
                          color: _gold,
                          fontVariations: const [FontVariation('wght', 700)],
                        ),
                      ),
                      const SizedBox(height: 4),
                      // The full line, invisible, keeps the box's height;
                      // the typed part is drawn over it.
                      Stack(
                        children: [
                          Opacity(
                            opacity: 0,
                            child: Text(fullText, style: textStyle),
                          ),
                          Text(
                            text,
                            key: const ValueKey('ending-caption'),
                            style: textStyle,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.images, required this.size});

  final ValueListenable<List<ui.Image>?> images;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: const Color(0xFF2A1A5E),
      border: Border.all(color: _gold, width: 2),
      borderRadius: BorderRadius.circular(4),
    ),
    clipBehavior: Clip.antiAlias,
    child: ValueListenableBuilder<List<ui.Image>?>(
      valueListenable: images,
      builder: (context, layers, _) => layers == null
          ? const Icon(Icons.person, color: _lavender)
          : CustomPaint(painter: _FacePainter(layers)),
    ),
  );
}

/// The head of the player's character (front-facing frame of the sheet).
class _FacePainter extends CustomPainter {
  const _FacePainter(this.layers);

  final List<ui.Image> layers;

  @override
  void paint(Canvas canvas, Size size) {
    const source = Rect.fromLTWH(32, 0, 32, 24);
    final height = size.width * 24 / 32;
    final destination = Rect.fromLTWH(
      0,
      (size.height - height) / 2 + size.height * 0.12,
      size.width,
      height,
    );
    for (final image in layers) {
      canvas.drawImageRect(
        image,
        source,
        destination,
        Paint()..filterQuality = FilterQuality.none,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FacePainter oldDelegate) =>
      !identical(oldDelegate.layers, layers);
}
