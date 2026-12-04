import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../ui/pixel_wordmark.dart';

class GameLoadingScreen extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final hasError = error != null;
    return Scaffold(
      backgroundColor: _ink,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/login_bg.jpg',
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const ColoredBox(color: _ink),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x1A0D0620),
                  Color(0x3D0D0620),
                  Color(0x1A0D0620),
                ],
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact =
                    constraints.maxWidth < 600 || constraints.maxHeight < 480;
                final wordmarkSize = (constraints.maxWidth * 0.065).clamp(
                  28.0,
                  56.0,
                );
                final meterWidth = (constraints.maxWidth - 48).clamp(
                  0.0,
                  520.0,
                );
                return Center(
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
                            _LoadingError(error: error!, onRetry: onRetry)
                          else ...[
                            Text(
                              message,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.pressStart2p(
                                color: Colors.white,
                                fontSize: compact ? 12 : 16,
                                height: 1.5,
                                shadows: const [
                                  Shadow(
                                    color: _ink,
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
                );
              },
            ),
          ),
        ],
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
