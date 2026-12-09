import 'package:flutter/material.dart';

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
    return ComputerFrame(
      label: 'LESSON ${lesson.number}',
      onBack: onBack,
      trailing: _LessonCounter(number: lesson.number),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _LearnColumn(lesson: lesson)),
                const SizedBox(width: 24),
                SizedBox(
                  width: 330,
                  child: ComputerCodeWindow(
                    filename: 'lesson_${lesson.number}.c',
                    code: lesson.code,
                    output: lesson.output,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ComputerActionRow(
            primary: ComputerPrimaryButton(
              label: 'TAKE THE TEST',
              onPressed: onTakeTest,
            ),
            secondary: ComputerSecondaryButton(
              label: 'Back to trail',
              onPressed: onBack,
            ),
          ),
        ],
      ),
    );
  }
}

class _LessonCounter extends StatelessWidget {
  const _LessonCounter({required this.number});

  final int number;

  @override
  Widget build(BuildContext context) {
    return Text(
      'LESSON $number / ${allLessons.length}',
      style: computerPixel(8, ComputerColors.label, height: 1),
    );
  }
}

class _LearnColumn extends StatelessWidget {
  const _LearnColumn({required this.lesson});

  final TutorialLesson lesson;

  @override
  Widget build(BuildContext context) {
    final points = lesson.points;
    Widget point(int index) => index < points.length
        ? _PointCard(number: index + 1, text: points[index])
        : const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ComputerSectionLabel(partLabelFor(lesson.number).replaceAll(':', ' ·')),
        const SizedBox(height: 10),
        Text(
          lesson.heading,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: computerBody(
            20,
            ComputerColors.text,
            weight: FontWeight.w700,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'WHAT YOU WILL LEARN',
          style: computerPixel(7, ComputerColors.soft, height: 1),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var row = 0; row * 2 < points.length; row++) ...[
                if (row > 0) const SizedBox(height: 10),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: point(row * 2)),
                      const SizedBox(width: 10),
                      Expanded(child: point(row * 2 + 1)),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _PointCard extends StatelessWidget {
  const _PointCard({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    final style = computerBody(12.5, ComputerColors.body, height: 1.4);
    return ComputerPanel(
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 24,
            child: Text(
              '$number',
              style: computerPixel(12, ComputerColors.yellow, height: 1.3),
            ),
          ),
          Expanded(
            child: ComputerFitText(
              TextSpan(
                children: [
                  for (final segment in parseBold(text))
                    TextSpan(
                      text: segment.text,
                      style: segment.bold
                          ? computerBody(
                              12.5,
                              ComputerColors.text,
                              weight: FontWeight.w800,
                              height: 1.4,
                            )
                          : null,
                    ),
                ],
              ),
              style: style,
            ),
          ),
        ],
      ),
    );
  }
}
