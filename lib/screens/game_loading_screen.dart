import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../ui/pixel_wordmark.dart';

class GameLoadingScreen extends StatefulWidget {
  const GameLoadingScreen({
    super.key,
    this.message = 'LOADING...',
    this.error,
    this.onRetry,
  });

  final String message;
  final Object? error;
  final VoidCallback? onRetry;

  static const _ink = Color(0xFF0D0620);
  static const _gold = Color(0xFFFFC933);
  static const _violet = Color(0xFF8F6BFF);

  @override
  State<GameLoadingScreen> createState() => _GameLoadingScreenState();
}

class _GameLoadingScreenState extends State<GameLoadingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sceneAnimation;

  @override
  void initState() {
    super.initState();
    _sceneAnimation = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _sceneAnimation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasError = widget.error != null;
    return Scaffold(
      backgroundColor: GameLoadingScreen._ink,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final compact =
              constraints.maxWidth < 600 || constraints.maxHeight < 480;
          final wordmarkSize = (constraints.maxWidth * 0.055).clamp(22.0, 56.0);
          final meterWidth = (constraints.maxWidth - 48).clamp(0.0, 520.0);
          final panRange = constraints.maxWidth * 0.015;
          return ClipRect(
            child: Stack(
              fit: StackFit.expand,
              clipBehavior: Clip.hardEdge,
              children: [
                AnimatedBuilder(
                  animation: _sceneAnimation,
                  builder: (context, child) => Positioned(
                    left: -2 * panRange + 2 * panRange * _sceneAnimation.value,
                    top: 0,
                    width: constraints.maxWidth + 2 * panRange,
                    height: constraints.maxHeight,
                    child: child!,
                  ),
                  child: Image.asset(
                    'assets/images/codenect-loading-background.png',
                    key: const ValueKey('loading-background'),
                    fit: BoxFit.cover,
                    filterQuality: FilterQuality.medium,
                    errorBuilder: (_, _, _) =>
                        const ColoredBox(color: GameLoadingScreen._ink),
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _LoadingScenePainter(_sceneAnimation),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _LoadingFireflyPainter(_sceneAnimation),
                    ),
                  ),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x1A0D0620),
                        Color(0x260D0620),
                        Color(0x1A0D0620),
                      ],
                    ),
                  ),
                ),
                SafeArea(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.all(compact ? 16 : 24),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 560),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Semantics(
                              label: 'Codenect logo',
                              image: true,
                              child: ExcludeSemantics(
                                child: PixelWordmark(size: wordmarkSize),
                              ),
                            ),
                            SizedBox(height: compact ? 24 : 40),
                            if (hasError)
                              _LoadingError(
                                error: widget.error!,
                                onRetry: widget.onRetry,
                              )
                            else ...[
                              Text(
                                widget.message,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.pressStart2p(
                                  color: Colors.white,
                                  fontSize: compact ? 12 : 16,
                                  height: 1.5,
                                  shadows: const [
                                    Shadow(
                                      color: GameLoadingScreen._ink,
                                      offset: Offset(2, 2),
                                      blurRadius: 2,
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: compact ? 12 : 18),
                              SizedBox(
                                width: meterWidth,
                                child: const _PixelLoadingBar(),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _LoadingScenePainter extends CustomPainter {
  _LoadingScenePainter(this.animation) : super(repaint: animation);

  final Animation<double> animation;

  @override
  void paint(Canvas canvas, Size size) {
    final phase = animation.value * math.pi * 2;
    final drift = math.sin(phase);
    final cloudPaint = Paint()
      ..color = const Color(0x1DAD9DFF)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    _paintCloud(
      canvas,
      Offset(
        size.width * 0.16 + drift * size.width * 0.018,
        size.height * 0.22,
      ),
      size.width * 0.2,
      size.height * 0.07,
      cloudPaint,
    );
    _paintCloud(
      canvas,
      Offset(
        size.width * 0.77 - drift * size.width * 0.014,
        size.height * 0.31,
      ),
      size.width * 0.17,
      size.height * 0.06,
      cloudPaint,
    );

    final sway = drift * size.width * 0.003;
    final branchPaint = Paint()
      ..color = const Color(0x228F6BFF)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = math.max(1.5, size.width * 0.002);
    final leftBranch = Path()
      ..moveTo(size.width * 0.035, size.height * 0.61)
      ..quadraticBezierTo(
        size.width * 0.075 + sway,
        size.height * 0.53,
        size.width * 0.14 + sway,
        size.height * 0.43,
      );
    final rightBranch = Path()
      ..moveTo(size.width * 0.965, size.height * 0.62)
      ..quadraticBezierTo(
        size.width * 0.925 + sway,
        size.height * 0.53,
        size.width * 0.86 + sway,
        size.height * 0.43,
      );
    canvas
      ..drawPath(leftBranch, branchPaint)
      ..drawPath(rightBranch, branchPaint);
  }

  void _paintCloud(
    Canvas canvas,
    Offset center,
    double width,
    double height,
    Paint paint,
  ) {
    canvas
      ..drawOval(
        Rect.fromCenter(center: center, width: width, height: height),
        paint,
      )
      ..drawOval(
        Rect.fromCenter(
          center: center.translate(-width * 0.18, -height * 0.2),
          width: width * 0.48,
          height: height * 0.95,
        ),
        paint,
      )
      ..drawOval(
        Rect.fromCenter(
          center: center.translate(width * 0.17, -height * 0.16),
          width: width * 0.42,
          height: height * 0.85,
        ),
        paint,
      );
  }

  @override
  bool shouldRepaint(covariant _LoadingScenePainter oldDelegate) => false;
}

class _LoadingFireflyPainter extends CustomPainter {
  _LoadingFireflyPainter(this.animation) : super(repaint: animation);

  final Animation<double> animation;

  @override
  void paint(Canvas canvas, Size size) {
    final phase = animation.value * math.pi * 2;
    final center = Offset(
      size.width * 0.72 + math.sin(phase) * size.width * 0.004,
      size.height * 0.62 + math.cos(phase) * size.height * 0.006,
    );
    final pulse = (math.sin(phase) + 1) / 2;
    final radius = size.shortestSide * (0.012 + pulse * 0.009);
    final glow = Paint()
      ..shader = RadialGradient(
        colors: [
          GameLoadingScreen._gold.withValues(alpha: 0.48 + pulse * 0.2),
          GameLoadingScreen._gold.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas
      ..drawCircle(center, radius, glow)
      ..drawCircle(
        center,
        math.max(2, size.shortestSide * 0.003),
        Paint()..color = GameLoadingScreen._gold,
      );
  }

  @override
  bool shouldRepaint(covariant _LoadingFireflyPainter oldDelegate) => false;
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

class _PixelLoadingBar extends StatefulWidget {
  const _PixelLoadingBar();

  @override
  State<_PixelLoadingBar> createState() => _PixelLoadingBarState();
}

class _PixelLoadingBarState extends State<_PixelLoadingBar>
    with SingleTickerProviderStateMixin {
  static const _segmentCount = 12;
  static const _activeCount = 3;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final start =
            ((_controller.value * (_segmentCount + _activeCount)).floor() -
                    _activeCount)
                .clamp(0, _segmentCount - _activeCount);
        return Container(
          key: const ValueKey('pixel-loading-meter'),
          height: 24,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFF120927),
            border: Border.all(color: GameLoadingScreen._violet, width: 2),
          ),
          child: Row(
            children: [
              for (var index = 0; index < _segmentCount; index++)
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 90),
                    margin: EdgeInsets.only(
                      right: index == _segmentCount - 1 ? 0 : 4,
                    ),
                    decoration: BoxDecoration(
                      color: index >= start && index < start + _activeCount
                          ? GameLoadingScreen._gold
                          : const Color(0xFF39275F),
                      border: Border.all(
                        color: index >= start && index < start + _activeCount
                            ? const Color(0xFFFFE58A)
                            : const Color(0xFF5A4488),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
