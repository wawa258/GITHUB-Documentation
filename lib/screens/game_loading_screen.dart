import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class GameLoadingScreen extends StatelessWidget {
  const GameLoadingScreen({
    super.key,
    this.message = 'LOADING GAME',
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
          SvgPicture.asset(
            'assets/images/codenect-loading-screen.svg',
            fit: BoxFit.cover,
            placeholderBuilder: (_) => const ColoredBox(color: _ink),
          ),
          Align(
            alignment: const Alignment(0, .82),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 560),
              margin: const EdgeInsets.all(24),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
              decoration: BoxDecoration(
                color: _ink.withValues(alpha: .88),
                border: Border.all(color: _violet, width: 3),
                boxShadow: const [
                  BoxShadow(color: _ink, offset: Offset(6, 6)),
                ],
              ),
              child: hasError
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'COULD NOT START',
                          style: const TextStyle(
                            color: _gold,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 10),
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
                              foregroundColor: _gold,
                              side: const BorderSide(color: _gold, width: 2),
                            ),
                            child: const Text('TRY AGAIN'),
                          ),
                        ],
                      ],
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          message,
                          style: const TextStyle(
                            color: _gold,
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const LinearProgressIndicator(
                          minHeight: 6,
                          color: _gold,
                          backgroundColor: Color(0xFF2A1668),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
