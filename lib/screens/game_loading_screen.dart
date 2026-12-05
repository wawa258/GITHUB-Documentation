import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../ui/animated_codenect_background.dart';
import '../ui/pixel_wordmark.dart';

class GameLoadingScreen extends StatefulWidget {
  const GameLoadingScreen({
    super.key,
    this.message = 'LOADING..',
    this.error,
    this.onRetry,
    this.onComplete,
  });

  final String message;
  final Object? error;
  final VoidCallback? onRetry;
  final VoidCallback? onComplete;

  static const minimumDisplayDuration = Duration(seconds: 10);
  static const _ink = Color(0xFF0D0620);
  static const _gold = Color(0xFFFFC933);
  static const _violet = Color(0xFF8F6BFF);

  @override
  State<GameLoadingScreen> createState() => _GameLoadingScreenState();
}

class _GameLoadingScreenState extends State<GameLoadingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _progressAnimation;

  @override
  void initState() {
    super.initState();
    _progressAnimation =
        AnimationController(
            vsync: this,
            duration: GameLoadingScreen.minimumDisplayDuration,
          )
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed) {
              widget.onComplete?.call();
            }
          })
          ..forward();
  }

  @override
  void dispose() {
    _progressAnimation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasError = widget.error != null;
    return Scaffold(
      backgroundColor: GameLoadingScreen._ink,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final logoSize = (constraints.maxWidth * 0.047).clamp(20.0, 48.0);
          final statusSize = (constraints.maxWidth * 0.019).clamp(9.0, 16.0);
          final barWidth = (constraints.maxWidth * 0.28).clamp(120.0, 320.0);
          final barHeight = (constraints.maxHeight * 0.08).clamp(16.0, 30.0);
          return Stack(
            fit: StackFit.expand,
            children: [
              const AnimatedCodenectBackground(),
              if (!hasError) ...[
                Positioned(
                  top: constraints.maxHeight * 0.29,
                  left: 12,
                  right: 12,
                  child: Center(
                    child: Semantics(
                      label: 'Codenect logo',
                      image: true,
                      child: ExcludeSemantics(
                        child: PixelWordmark(size: logoSize),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: constraints.maxHeight * 0.545,
                  left: 12,
                  right: 12,
                  child: Semantics(
                    label: widget.message,
                    liveRegion: true,
                    child: Text(
                      widget.message,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.pressStart2p(
                        color: Colors.white,
                        fontSize: statusSize,
                        shadows: const [
                          Shadow(
                            color: GameLoadingScreen._ink,
                            offset: Offset(2, 2),
                            blurRadius: 2,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: constraints.maxHeight * 0.63,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: AnimatedBuilder(
                      animation: _progressAnimation,
                      builder: (context, child) {
                        final progress = _progressAnimation.value;
                        return _PixelLoadingBar(
                          width: barWidth,
                          height: barHeight,
                          progress: progress,
                        );
                      },
                    ),
                  ),
                ),
              ],
              if (hasError)
                SafeArea(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: _LoadingError(
                        error: widget.error!,
                        onRetry: widget.onRetry,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _PixelLoadingBar extends StatelessWidget {
  const _PixelLoadingBar({
    required this.width,
    required this.height,
    required this.progress,
  });

  final double width;
  final double height;
  final double progress;

  @override
  Widget build(BuildContext context) {
    const segmentCount = 16;
    final fill = progress.clamp(0.0, 1.0) * segmentCount;
    return Semantics(
      key: const ValueKey('loading-progress-semantics'),
      label: 'Loading progress',
      value: '${(progress.clamp(0.0, 1.0) * 100).round()}%',
      child: ExcludeSemantics(
        child: Container(
          key: const ValueKey('pixel-loading-meter'),
          width: width,
          height: height,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: const Color(0xFF170E20),
            border: Border.all(color: const Color(0xFFB98845), width: 2),
          ),
          child: Row(
            children: [
              for (var index = 0; index < segmentCount; index++)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: index == segmentCount - 1 ? 0 : 2,
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) => Stack(
                        fit: StackFit.expand,
                        children: [
                          const ColoredBox(color: Color(0xFF302038)),
                          Positioned(
                            left: 0,
                            top: 0,
                            bottom: 0,
                            width:
                                constraints.maxWidth *
                                (fill - index).clamp(0.0, 1.0),
                            child: ColoredBox(
                              key: ValueKey(
                                'pixel-loading-segment-$index-fill',
                              ),
                              color: GameLoadingScreen._gold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoadingError extends StatelessWidget {
  const _LoadingError({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: GameLoadingScreen._ink.withValues(alpha: .9),
        border: Border.all(color: GameLoadingScreen._violet, width: 3),
        boxShadow: const [
          BoxShadow(color: GameLoadingScreen._ink, offset: Offset(6, 6)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'COULD NOT START',
            style: GoogleFonts.pressStart2p(
              color: GameLoadingScreen._gold,
              fontSize: 14,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            error.toString(),
            style: const TextStyle(color: Colors.white),
            textAlign: TextAlign.center,
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: onRetry,
              style: OutlinedButton.styleFrom(
                foregroundColor: GameLoadingScreen._gold,
                side: const BorderSide(
                  color: GameLoadingScreen._gold,
                  width: 2,
                ),
              ),
              child: const Text('TRY AGAIN'),
            ),
          ],
        ],
      ),
    );
  }
}
