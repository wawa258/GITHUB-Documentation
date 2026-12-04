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
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 68, 68, 8),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxHeight < 500;
              final contentPadding = compact ? 8.0 : 14.0;
              final headerHeight = compact ? 30.0 : 38.0;

              return Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: ComputerColors.purpleBorder,
                    width: 2,
                  ),
                ),
                child: CustomPaint(
                  painter: const ComputerGridPainter(),
                  child: Padding(
                    padding: EdgeInsets.all(contentPadding),
                    child: Column(
                      children: [
                        SizedBox(
                          height: headerHeight,
                          child: ComputerHeader(
                            rightLabel: '/ AT YOUR COMPUTER',
                            compact: compact,
                          ),
                        ),
                        SizedBox(height: compact ? 6 : 10),
                        Expanded(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                flex: 45,
                                child: Column(
                                  children: [
                                    Expanded(
                                      child: _CodePanel(compact: compact),
                                    ),
                                    SizedBox(height: compact ? 6 : 10),
                                    SizedBox(
                                      height: compact ? 38 : 52,
                                      width: double.infinity,
                                      child: PixelYellowButton(
                                        label: 'START TUTORIAL',
                                        onPressed: onStart,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: compact ? 12 : 18),
                              Expanded(
                                flex: 55,
                                child: Column(
                                  children: [
                                    const Expanded(
                                      child: SingleChildScrollView(
                                        child: _TutorialPanel(),
                                      ),
                                    ),
                                    SizedBox(height: compact ? 6 : 10),
                                    SizedBox(
                                      height: compact ? 38 : 46,
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: RetroOutlinedButton(
                                              label: 'Skip tutorial',
                                              onPressed: onSkip,
                                            ),
                                          ),
                                          SizedBox(width: compact ? 6 : 10),
                                          Expanded(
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
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CodePanel extends StatelessWidget {
  const _CodePanel({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final titleHeight = compact ? 26.0 : 34.0;
    final outputHeight = compact ? 44.0 : 58.0;
    final codeFontSize = compact ? 9.0 : 11.0;

    return Container(
      decoration: BoxDecoration(
        color: ComputerColors.codeBackground,
        border: Border.all(color: ComputerColors.purpleBorder, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: titleHeight,
            color: const Color(0xFF2A1B52),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                const _WindowDot(Color(0xFFFF5F57)),
                const SizedBox(width: 5),
                const _WindowDot(Color(0xFFFEBC2E)),
                const SizedBox(width: 5),
                const _WindowDot(Color(0xFF28C840)),
                const SizedBox(width: 8),
                Text(
                  'hello.c',
                  style: TextStyle(
                    color: const Color(0xFFD8CEF8),
                    fontFamily: 'monospace',
                    fontSize: compact ? 9 : 11,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.fromLTRB(6, compact ? 5 : 8, 6, 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: compact ? 18 : 26,
                    child: Text(
                      '1\n2\n3\n4\n5',
                      style: TextStyle(
                        color: const Color(0xFF77718A),
                        fontFamily: 'monospace',
                        fontSize: codeFontSize,
                        height: compact ? 1.3 : 1.5,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '#include <stdio.h>\n'
                      'int main(void) {\n'
                      '  printf("Hello!\\n");\n'
                      '  return 0;\n'
                      '}',
                      style: TextStyle(
                        color: const Color(0xFFE8E3F7),
                        fontFamily: 'monospace',
                        fontSize: codeFontSize,
                        height: compact ? 1.3 : 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            height: outputHeight,
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: ComputerColors.purpleBorder, width: 2),
              ),
            ),
            padding: EdgeInsets.fromLTRB(8, compact ? 4 : 6, 8, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'OUTPUT',
                  style: TextStyle(
                    color: ComputerColors.purpleLight,
                    fontSize: compact ? 7 : 8,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
                SizedBox(height: compact ? 2 : 4),
                Text(
                  'Hello, World!',
                  style: TextStyle(
                    color: ComputerColors.green,
                    fontFamily: 'monospace',
                    fontSize: compact ? 9 : 11,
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
  const _TutorialPanel();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 2, 4, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'C BASICS TUTORIAL · WILLOWMERE HAMLET',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: ComputerColors.purpleLight,
              fontSize: 9,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'WELCOME TO THE C BASICS TUTORIAL',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.pressStart2p(
              color: ComputerColors.yellow,
              fontSize: 12,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Learn C one small step at a time. Each lesson has a short '
            'explanation, an example program and a two-question test.',
            style: TextStyle(
              color: Color(0xFFD8CEF8),
              fontSize: 12,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 10),
          const Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _Chip('9 LESSONS'),
              _Chip('3 PARTS'),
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
      height: 26,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border.all(color: ComputerColors.purpleBorder, width: 2),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 7,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}
