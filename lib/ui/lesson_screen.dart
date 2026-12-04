import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/tutorial_data.dart';
import 'computer_widgets.dart';

class LessonScreen extends StatelessWidget {
  const LessonScreen({
    super.key,
    required this.lesson,
    required this.onBack,
    required this.onTakeTest,
  });

  final TutorialLesson lesson;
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
                                  onBack: onBack,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                partLabelFor(lesson.number),
                                style: const TextStyle(
                                  color: ComputerColors.purpleLight,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.8,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                lesson.heading,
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

  final TutorialLesson lesson;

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
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            text: TextSpan(
                              style: const TextStyle(
                                color: Color(0xFFD8CEF8),
                                fontSize: 13,
                                height: 1.3,
                              ),
                              children: [
                                for (final segment in parseBold(
                                  lesson.points[index],
                                ))
                                  TextSpan(
                                    text: segment.text,
                                    style: segment.bold
                                        ? const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w900,
                                          )
                                        : null,
                                  ),
                              ],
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

  final TutorialLesson lesson;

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
                  child: SingleChildScrollView(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Text(
                        lesson.code,
                        softWrap: false,
                        style: const TextStyle(
                          color: Color(0xFFE8E3F7),
                          fontFamily: 'monospace',
                          fontSize: 11,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 7),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: ComputerColors.purpleBorder,
                    width: 2,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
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
                    Expanded(
                      child: Text(
                        lesson.output,
                        style: const TextStyle(
                          color: ComputerColors.green,
                          fontFamily: 'monospace',
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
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
