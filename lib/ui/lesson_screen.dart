import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'computer_widgets.dart';

class LessonData {
  const LessonData({
    required this.number,
    required this.part,
    required this.title,
    required this.points,
    required this.code,
    required this.output,
  });

  final int number;
  final String part;
  final String title;
  final List<List<TextSpan>> points;
  final String code;
  final String output;
}

final lesson1 = LessonData(
  number: 1,
  part: 'PART 1: ORCHARD & POND',
  title: 'LESSON 1: HELLO, C!',
  points: [
    [
      const TextSpan(text: 'Every C program starts running at '),
      const TextSpan(
        text: 'main()',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
      ),
      const TextSpan(text: '.'),
    ],
    [
      const TextSpan(
        text: '#include',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
      ),
      const TextSpan(text: ' pulls in a library.'),
    ],
    [
      const TextSpan(
        text: 'printf',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
      ),
      const TextSpan(text: ' prints text to the screen.'),
    ],
    [const TextSpan(text: 'Statements end with a semicolon.')],
  ],
  code:
      '#include <stdio.h>\n\n'
      'int main(void) {\n'
      '    printf("Hello, World!\\n");\n'
      '    return 0;\n'
      '}',
  output: 'Hello, World!',
);

class LessonScreen extends StatelessWidget {
  const LessonScreen({
    super.key,
    required this.lesson,
    required this.onBack,
    required this.onTakeTest,
  });

  final LessonData lesson;
  final VoidCallback onBack;
  final VoidCallback onTakeTest;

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
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SizedBox(
                                height: 42,
                                child: ComputerHeader(
                                  rightLabel: '/ LESSON ${lesson.number}',
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                lesson.part,
                                style: const TextStyle(
                                  color: ComputerColors.purpleLight,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.8,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                lesson.title,
                                style: GoogleFonts.pressStart2p(
                                  color: ComputerColors.yellow,
                                  fontSize: 14,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Expanded(
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(
                                      flex: 55,
                                      child: _LearnPanel(lesson: lesson),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      flex: 45,
                                      child: _ExamplePanel(lesson: lesson),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                height: 56,
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 20,
                                      child: RetroOutlinedButton(
                                        label: 'Back to trail',
                                        onPressed: onBack,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      flex: 80,
                                      child: PixelYellowButton(
                                        label: 'TAKE THE TEST',
                                        onPressed: onTakeTest,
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

class _LearnPanel extends StatelessWidget {
  const _LearnPanel({required this.lesson});

  final LessonData lesson;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'WHAT YOU WILL LEARN',
          style: TextStyle(
            color: ComputerColors.purpleLight,
            fontSize: 9,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 7),
        Expanded(
          child: Column(
            children: [
              for (var index = 0; index < lesson.points.length; index++) ...[
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: ComputerColors.purpleBackground,
                      border: Border.all(
                        color: ComputerColors.purpleBorder,
                        width: 2,
                      ),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 38,
                          child: Text(
                            '${index + 1}',
                            style: GoogleFonts.pressStart2p(
                              color: ComputerColors.yellow,
                              fontSize: 10,
                            ),
                          ),
                        ),
                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              style: const TextStyle(
                                color: Color(0xFFD8CEF8),
                                fontSize: 13,
                                height: 1.3,
                              ),
                              children: lesson.points[index],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (index < lesson.points.length - 1) const SizedBox(height: 8),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ExamplePanel extends StatelessWidget {
  const _ExamplePanel({required this.lesson});

  final LessonData lesson;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'EXAMPLE',
          style: TextStyle(
            color: ComputerColors.purpleLight,
            fontSize: 9,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 7),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: ComputerColors.codeBackground,
                    border: Border.all(
                      color: ComputerColors.purpleBorder,
                      width: 2,
                    ),
                  ),
                  child: Text(
                    lesson.code,
                    style: const TextStyle(
                      color: Color(0xFFE8E3F7),
                      fontFamily: 'monospace',
                      fontSize: 11,
                      height: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 7),
              Container(
                height: 34,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                alignment: Alignment.centerLeft,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: ComputerColors.purpleBorder,
                    width: 2,
                  ),
                ),
                child: Row(
                  children: [
                    const Text(
                      'OUTPUT',
                      style: TextStyle(
                        color: ComputerColors.purpleLight,
                        fontSize: 8,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      lesson.output,
                      style: const TextStyle(
                        color: ComputerColors.green,
                        fontFamily: 'monospace',
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
