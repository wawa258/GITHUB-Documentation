import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'animated_codenect_background.dart';
import 'pixel_wordmark.dart';

class PressEnterScreen extends StatefulWidget {
  const PressEnterScreen({super.key, required this.onEnter});

  final VoidCallback onEnter;

  @override
  State<PressEnterScreen> createState() => _PressEnterScreenState();
}

class _PressEnterScreenState extends State<PressEnterScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _promptAnimation;
  late final Animation<double> _promptOpacity;

  @override
  void initState() {
    super.initState();
    _promptAnimation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _promptOpacity = Tween<double>(begin: 0.45, end: 1).animate(
      CurvedAnimation(parent: _promptAnimation, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _promptAnimation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0620),
      body: Focus(
        autofocus: true,
        onKeyEvent: (node, event) {
          if (event is KeyDownEvent &&
              (event.logicalKey == LogicalKeyboardKey.enter ||
                  event.logicalKey == LogicalKeyboardKey.numpadEnter ||
                  event.logicalKey == LogicalKeyboardKey.space)) {
            widget.onEnter();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onEnter,
          child: Semantics(
            button: true,
            label: 'Press Enter to start Codenect',
            excludeSemantics: true,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final logoSize = (constraints.maxWidth * 0.047).clamp(
                  20.0,
                  48.0,
                );
                final promptSize = (constraints.maxWidth * 0.019).clamp(
                  9.0,
                  16.0,
                );
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    const AnimatedCodenectBackground(),
                    Positioned(
                      top: constraints.maxHeight * 0.29,
                      left: 12,
                      right: 12,
                      child: Center(
                        child: ExcludeSemantics(
                          child: PixelWordmark(size: logoSize),
                        ),
                      ),
                    ),
                    Positioned(
                      top: constraints.maxHeight * 0.55,
                      left: 12,
                      right: 12,
                      child: Center(
                        child: FadeTransition(
                          key: const ValueKey('enter-prompt-animation'),
                          opacity: _promptOpacity,
                          child: Text(
                            'Enter',
                            key: const ValueKey('enter-prompt'),
                            style: GoogleFonts.pressStart2p(
                              color: Colors.white,
                              fontSize: promptSize,
                              shadows: const [
                                Shadow(
                                  color: Color(0xFF0D0620),
                                  offset: Offset(2, 2),
                                  blurRadius: 2,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
