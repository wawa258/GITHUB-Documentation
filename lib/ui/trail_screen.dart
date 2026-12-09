import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/tutorial_data.dart';
import 'computer_widgets.dart';

class TrailScreen extends StatelessWidget {
  const TrailScreen({
    super.key,
    required this.completed,
    required this.onOpenLesson,
    required this.onSkip,
    required this.onClose,
    this.onPause,
  });

  final Set<int> completed;
  final void Function(int) onOpenLesson;
  final VoidCallback onSkip;
  final VoidCallback onClose;
  final VoidCallback? onPause;

  int? get _nextLesson {
    for (final part in tutorialParts) {
      for (final lesson in part.lessons) {
        final unlocked =
            lesson.number == 1 || completed.contains(lesson.number - 1);
        if (unlocked && !completed.contains(lesson.number)) {
          return lesson.number;
        }
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final next = _nextLesson;
    final total = allLessons.length;

    return PopScope<void>(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && onPause == null) onClose();
      },
      child: Focus(
        autofocus: true,
        onKeyEvent: (node, event) {
          if (event is KeyDownEvent &&
              event.logicalKey == LogicalKeyboardKey.escape) {
            (onPause ?? onClose)();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: ComputerFrame(
          label: 'TUTORIAL TRAIL',
          onBack: onClose,
          trailing: _DoneChip(done: completed.length, total: total),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ComputerSectionLabel(
                          'C BASICS · ${tutorialParts.length} PARTS · '
                          '$total LESSONS',
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Tutorial Trail',
                          style: computerBody(
                            20,
                            ComputerColors.text,
                            weight: FontWeight.w700,
                            height: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  SizedBox(
                    width: 200,
                    child: _TrailProgress(done: completed.length, total: total),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (
                      var index = 0;
                      index < tutorialParts.length;
                      index++
                    ) ...[
                      if (index > 0) const SizedBox(width: 12),
                      Expanded(
                        child: _TrailPartPanel(
                          part: tutorialParts[index],
                          completed: completed,
                          currentLesson: next,
                          onOpenLesson: onOpenLesson,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              ComputerActionRow(
                primary: ComputerPrimaryButton(
                  label: next == null
                      ? 'ALL LESSONS DONE'
                      : 'START LESSON $next',
                  onPressed: next == null ? null : () => onOpenLesson(next),
                ),
                secondary: ComputerSecondaryButton(
                  label: 'Skip tutorial',
                  onPressed: onSkip,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DoneChip extends StatelessWidget {
  const _DoneChip({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    return ComputerPanel(
      shadow: false,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      child: Text(
        '$done / $total DONE',
        style: computerPixel(8, ComputerColors.text, height: 1),
      ),
    );
  }
}

class _TrailProgress extends StatelessWidget {
  const _TrailProgress({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final value = total == 0 ? 0.0 : (done / total).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'PROGRESS ${(value * 100).round()}%',
          style: computerPixel(7, ComputerColors.soft, height: 1),
        ),
        const SizedBox(height: 7),
        Container(
          height: 8,
          decoration: BoxDecoration(
            color: ComputerColors.strip,
            border: Border.all(color: ComputerColors.divider),
          ),
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: value,
            heightFactor: 1,
            child: const ColoredBox(color: ComputerColors.yellow),
          ),
        ),
      ],
    );
  }
}

class _TrailPartPanel extends StatelessWidget {
  const _TrailPartPanel({
    required this.part,
    required this.completed,
    required this.currentLesson,
    required this.onOpenLesson,
  });

  final TutorialPart part;
  final Set<int> completed;
  final int? currentLesson;
  final void Function(int) onOpenLesson;

  @override
  Widget build(BuildContext context) {
    final doneHere = part.lessons
        .where((lesson) => completed.contains(lesson.number))
        .length;
    return ComputerPanel(
      color: ComputerColors.window,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  part.label,
                  style: computerPixel(7, ComputerColors.label, height: 1),
                ),
              ),
              Text(
                '$doneHere/${part.lessons.length}',
                style: computerPixel(7, ComputerColors.soft, height: 1),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            part.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: computerBody(
              13,
              ComputerColors.text,
              weight: FontWeight.w700,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Column(
              children: [
                for (var index = 0; index < part.lessons.length; index++) ...[
                  if (index > 0) const SizedBox(height: 7),
                  Expanded(
                    child: _TrailLessonRow(
                      lesson: part.lessons[index],
                      unlocked:
                          part.lessons[index].number == 1 ||
                          completed.contains(part.lessons[index].number - 1),
                      completed: completed.contains(part.lessons[index].number),
                      current: part.lessons[index].number == currentLesson,
                      onTap: onOpenLesson,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TrailLessonRow extends StatelessWidget {
  const _TrailLessonRow({
    required this.lesson,
    required this.unlocked,
    required this.completed,
    required this.current,
    required this.onTap,
  });

  final TutorialLesson lesson;
  final bool unlocked;
  final bool completed;
  final bool current;
  final void Function(int) onTap;

  @override
  Widget build(BuildContext context) {
    final open = unlocked || completed;
    final numberColor = current
        ? ComputerColors.yellow
        : open
        ? ComputerColors.soft
        : ComputerColors.muted;
    final textColor = current
        ? ComputerColors.yellow
        : open
        ? ComputerColors.text
        : ComputerColors.muted;

    return Material(
      color: current ? ComputerColors.raised : ComputerColors.card,
      child: InkWell(
        onTap: open ? () => onTap(lesson.number) : null,
        hoverColor: ComputerColors.raised,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            border: Border.all(
              color: current ? ComputerColors.yellow : ComputerColors.divider,
              width: current ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 22,
                child: Text(
                  '${lesson.number}',
                  style: computerPixel(9, numberColor, height: 1),
                ),
              ),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    lesson.title,
                    style: computerBody(
                      12,
                      textColor,
                      weight: FontWeight.w600,
                      height: 1.2,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              if (completed)
                const Icon(Icons.check, color: ComputerColors.green, size: 15)
              else if (!unlocked)
                const Icon(
                  Icons.lock_outline,
                  color: ComputerColors.muted,
                  size: 14,
                )
              else if (current)
                const Icon(
                  Icons.play_arrow,
                  color: ComputerColors.yellow,
                  size: 15,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
