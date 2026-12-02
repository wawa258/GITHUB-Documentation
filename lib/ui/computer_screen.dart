import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'computer_widgets.dart';

class ComputerScreen extends StatelessWidget {
  const ComputerScreen({
    super.key,
    required this.onStart,
    required this.onSkip,
    required this.onLeave,
  });

  final VoidCallback onStart;
  final VoidCallback onSkip;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black54,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final availableWidth = constraints.maxWidth - 24;
            final availableHeight = constraints.maxHeight - 24;

            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(12),
                child: FittedBox(
                  fit: BoxFit.contain,
                  child: SizedBox(
                    width: availableWidth.clamp(320, 920).toDouble(),
                    height: availableHeight.clamp(220, 430).toDouble(),
                    child: CustomPaint(
                      painter: const ComputerGridPainter(),
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: ComputerColors.purpleBorder,
                            width: 2,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                          child: Column(
                            children: [
                              const SizedBox(
                                height: 42,
                                child: ComputerHeader(
                                  rightLabel: '/ AT YOUR COMPUTER',
                                ),
                              ),
                              const SizedBox(height: 10),
                              Expanded(
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(flex: 45, child: _CodePanel()),
                                    const SizedBox(width: 18),
                                    Expanded(flex: 55, child: _TutorialPanel()),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                height: 56,
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 40,
                                      child: PixelYellowButton(
                                        label: 'START TUTORIAL',
                                        onPressed: onStart,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      flex: 24,
                                      child: RetroOutlinedButton(
                                        label: 'Skip tutorial',
                                        onPressed: onSkip,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      flex: 36,
                                      child: RetroOutlinedButton(
                                        label: 'Leave computer',
                                        onPressed: onLeave,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _CodePanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: ComputerColors.codeBackground,
        border: Border.all(color: ComputerColors.purpleBorder, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 34,
            color: const Color(0xFF2A1B52),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: const Row(
              children: [
                _WindowDot(Color(0xFFFF5F57)),
                SizedBox(width: 6),
                _WindowDot(Color(0xFFFEBC2E)),
                SizedBox(width: 6),
                _WindowDot(Color(0xFF28C840)),
                SizedBox(width: 10),
                Text(
                  'hello.c',
                  style: TextStyle(
                    color: Color(0xFFD8CEF8),
                    fontFamily: 'monospace',
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  SizedBox(
                    width: 26,
                    child: Text(
                      '1\n2\n3\n4\n5\n6\n7',
                      style: TextStyle(
                        color: Color(0xFF77718A),
                        fontFamily: 'monospace',
                        fontSize: 11,
                        height: 1.5,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '// your first C program\n'
                      '#include <stdio.h>\n'
                      '\n'
                      'int main(void) {\n'
                      '    printf("Hello, World!\\n");\n'
                      '    return 0;\n'
                      '}',
                      style: TextStyle(
                        color: Color(0xFFE8E3F7),
                        fontFamily: 'monospace',
                        fontSize: 11,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            height: 58,
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: ComputerColors.purpleBorder, width: 2),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'OUTPUT',
                  style: TextStyle(
                    color: ComputerColors.purpleLight,
                    fontSize: 8,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Hello, World!',
                  style: TextStyle(
                    color: ComputerColors.green,
                    fontFamily: 'monospace',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WindowDot extends StatelessWidget {
  const _WindowDot(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _TutorialPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 12, 6, 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'C BASICS TUTORIAL · WILLOWMERE HAMLET',
            style: TextStyle(
              color: ComputerColors.purpleLight,
              fontSize: 9,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'WELCOME TO THE C BASICS\nTUTORIAL',
            style: GoogleFonts.pressStart2p(
              color: ComputerColors.yellow,
              fontSize: 16,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Learn C one small step at a time. Each lesson has a short '
            'explanation, an example program and a two-question test.',
            style: TextStyle(
              color: Color(0xFFD8CEF8),
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          const Row(
            children: [
              _Chip('9 LESSONS'),
              SizedBox(width: 8),
              _Chip('3 PARTS'),
              SizedBox(width: 8),
              _Chip('2-QUESTION TESTS'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border.all(color: ComputerColors.purpleBorder, width: 2),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 8,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}
