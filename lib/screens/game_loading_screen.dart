import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';

import '../ui/animated_codenect_background.dart';
import '../ui/pixel_wordmark.dart';

/// Reports how far a [LoadingStep] has got, from 0 to 1.
typedef LoadingReport = void Function(double fraction);

/// One real piece of startup work shown on the [GameLoadingScreen].
class LoadingStep {
  const LoadingStep(this.label, this.run, {this.weight = 1});

  /// Shown under the bar while this step runs, e.g. 'LOADING FONTS'.
  final String label;

  /// Does the work. Call the report callback with a fraction between 0 and 1
  /// to move the bar along while the step runs (optional).
  final Future<void> Function(BuildContext context, LoadingReport report) run;

  /// How much of the bar this step fills compared with the other steps.
  final double weight;
}

/// The Codenect loading screen: the animated night scene, the logo and a
/// progress bar that follows the real [steps] as they finish.
class GameLoadingScreen extends StatefulWidget {
  const GameLoadingScreen({
    super.key,
    this.message = 'LOADING',
    this.steps = const [],
    this.error,
    this.onRetry,
    this.onComplete,
    this.minimumDisplayDuration = defaultMinimumDisplayDuration,
  });

  /// Shown above the bar on the left.
  final String message;

  /// The work to do, in order. The bar fills as each step reports progress.
  final List<LoadingStep> steps;

  /// An error found outside the screen; shows the error panel.
  final Object? error;

  /// Called by the error panel's TRY AGAIN button for an outside [error].
  /// Errors from [steps] are retried by the screen itself.
  final VoidCallback? onRetry;

  /// Called once every step is done and the bar has reached 100%.
  final VoidCallback? onComplete;

  /// The bar never fills faster than this, so the screen does not flash by.
  final Duration minimumDisplayDuration;

  static const defaultMinimumDisplayDuration = Duration(milliseconds: 1600);
  static const _ink = Color(0xFF0D0620);
  static const _gold = Color(0xFFFFDA3E);
  static const _goldLight = Color(0xFFFFF1B8);
  static const _label = Color(0xFFDCD3F0);
  static const _violet = Color(0xFF8F6BFF);

  @override
  State<GameLoadingScreen> createState() => _GameLoadingScreenState();
}

class _GameLoadingScreenState extends State<GameLoadingScreen>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;
  Duration _elapsed = Duration.zero;

  /// What the finished work adds up to (0–1).
  double _target = 0;

  /// What the bar shows; eases toward [_target].
  double _shown = 0;

  String? _stepLabel;
  Object? _stepError;
  bool _stepsDone = false;
  bool _completed = false;
  int _run = 0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick)..start();
    if (widget.error == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _runSteps());
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  Future<void> _runSteps() async {
    final run = ++_run;
    final steps = widget.steps;
    final total = steps.fold<double>(0, (sum, step) => sum + step.weight);
    var finished = 0.0;
    setState(() {
      _stepError = null;
      _stepsDone = false;
      _target = 0;
    });
    try {
      for (final step in steps) {
        if (!mounted || run != _run) return;
        setState(() => _stepLabel = step.label);
        final base = finished;
        await step.run(context, (fraction) {
          if (!mounted || run != _run || total <= 0) return;
          final value = (base + step.weight * fraction.clamp(0.0, 1.0)) / total;
          if (value > _target) _target = value;
        });
        finished += step.weight;
        if (total > 0) _target = math.max(_target, finished / total);
      }
    } on Object catch (error) {
      if (!mounted || run != _run) return;
      setState(() => _stepError = error);
      return;
    }
    if (!mounted || run != _run) return;
    setState(() {
      _target = 1;
      _stepsDone = true;
    });
  }

  void _tick(Duration now) {
    final dt = (now - _lastTick).inMicroseconds / 1e6;
    _lastTick = now;
    _elapsed = now;
    if (_hasError) return;

    final minimum = widget.minimumDisplayDuration.inMicroseconds;
    final timeCap = minimum <= 0
        ? 1.0
        : (_elapsed.inMicroseconds / minimum).clamp(0.0, 1.0);
    final goal = math.min(_target, timeCap);
    // Ease toward the real progress, but always visibly creep forward.
    final next = math.min(
      goal,
      _shown + math.max((goal - _shown) * math.min(1, dt * 6), dt * 0.25),
    );
    if (next != _shown) setState(() => _shown = next);

    if (_stepsDone && _shown >= 1 && !_completed) {
      _completed = true;
      Timer(const Duration(milliseconds: 250), () {
        if (mounted) widget.onComplete?.call();
      });
    }
  }

  bool get _hasError => widget.error != null || _stepError != null;

  void _retry() {
    if (_stepError != null) {
      _runSteps();
    } else {
      widget.onRetry?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final error = widget.error ?? _stepError;
    return Scaffold(
      backgroundColor: GameLoadingScreen._ink,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final height = constraints.maxHeight;
          final logoSize = (width * 0.047).clamp(20.0, 52.0);
          final barWidth = (width * 0.26).clamp(220.0, 360.0);
          return Stack(
            fit: StackFit.expand,
            children: [
              const AnimatedCodenectBackground(),
              if (error == null) ...[
                Positioned(
                  top: height * 0.29,
                  left: 12,
                  right: 12,
                  child: Center(
                    child: Semantics(
                      label: 'Codenect logo',
                      image: true,
                      child: ExcludeSemantics(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: PixelWordmark(size: logoSize),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: height * 0.545,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: _LoadingBar(
                      width: math.min(barWidth, width - 32),
                      progress: _shown,
                      message: widget.message,
                      step: _stepsDone ? null : _stepLabel,
                    ),
                  ),
                ),
              ] else
                SafeArea(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: _LoadingError(
                        error: error,
                        onRetry: _stepError != null || widget.onRetry != null
                            ? _retry
                            : null,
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

/// LOADING ··· 56%, a thin gold bar with a bright head, and the current step.
class _LoadingBar extends StatelessWidget {
  const _LoadingBar({
    required this.width,
    required this.progress,
    required this.message,
    required this.step,
  });

  final double width;
  final double progress;
  final String message;
  final String? step;

  static const _shadow = [
    Shadow(color: GameLoadingScreen._ink, offset: Offset(1, 1)),
  ];

  @override
  Widget build(BuildContext context) {
    final value = progress.clamp(0.0, 1.0);
    final percent = '${(value * 100).floor()}%';
    return SizedBox(
      width: width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    message,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.pressStart2p(
                      color: GameLoadingScreen._label,
                      fontSize: 9,
                      letterSpacing: 2.5,
                      shadows: _shadow,
                    ),
                  ),
                ),
              ),
              ExcludeSemantics(
                child: Text(
                  percent,
                  key: const ValueKey('visible-loading-percentage'),
                  style: GoogleFonts.pressStart2p(
                    color: GameLoadingScreen._gold,
                    fontSize: 9,
                    shadows: _shadow,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Semantics(
            key: const ValueKey('loading-progress-semantics'),
            label: 'Loading progress',
            value: percent,
            child: SizedBox(
              key: const ValueKey('pixel-loading-meter'),
              height: 9,
              child: CustomPaint(painter: _BarPainter(value)),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 12,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Text(
                step ?? '',
                key: ValueKey(step),
                textAlign: TextAlign.center,
                style: GoogleFonts.pressStart2p(
                  color: GameLoadingScreen._label.withValues(alpha: 0.6),
                  fontSize: 6,
                  letterSpacing: 1.5,
                  shadows: _shadow,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BarPainter extends CustomPainter {
  const _BarPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const trackHeight = 5.0;
    const headWidth = 7.0;
    final top = size.height - trackHeight;
    final track = Rect.fromLTWH(0, top, size.width, trackHeight);
    canvas.drawRect(
      track,
      Paint()..color = const Color(0xFFCDBBFF).withValues(alpha: 0.16),
    );
    if (progress <= 0) return;

    final end = size.width * progress;
    final fill = Rect.fromLTWH(0, top, end, trackHeight);
    canvas
      ..drawRect(
        fill.inflate(2),
        Paint()
          ..color = GameLoadingScreen._gold.withValues(alpha: 0.25)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      )
      ..drawRect(fill, Paint()..color = GameLoadingScreen._gold);

    // The bright head, a little taller than the bar.
    final headLeft = (end - headWidth).clamp(0.0, size.width - headWidth);
    final head = Rect.fromLTWH(headLeft, 0, headWidth, size.height);
    canvas
      ..drawRect(
        head.inflate(2),
        Paint()
          ..color = GameLoadingScreen._goldLight.withValues(alpha: 0.35)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      )
      ..drawRect(head, Paint()..color = GameLoadingScreen._goldLight);
  }

  @override
  bool shouldRepaint(_BarPainter old) => old.progress != progress;
}

class _LoadingError extends StatelessWidget {
  const _LoadingError({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 520),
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
