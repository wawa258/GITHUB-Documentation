import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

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
        child: Material(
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
                        height: availableHeight.clamp(280, 430).toDouble(),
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
                              padding: const EdgeInsets.fromLTRB(
                                14,
                                10,
                                14,
                                10,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  SizedBox(
                                    height: 38,
                                    child: _TrailHeader(
                                      completedCount: completed.length,
                                      onBack: onClose,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'TUTORIAL TRAIL',
                                    style: GoogleFonts.pressStart2p(
                                      color: ComputerColors.yellow,
                                      fontSize: 15,
                                      height: 1.3,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Expanded(
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        for (
                                          var index = 0;
                                          index < tutorialParts.length;
                                          index++
                                        ) ...[
                                          if (index > 0)
                                            const SizedBox(width: 12),
                                          Expanded(
                                            child: _TrailPartPanel(
                                              part: tutorialParts[index],
                                              completed: completed,
                                              currentLesson: _nextLesson,
                                              onOpenLesson: onOpenLesson,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  SizedBox(
                                    height: 56,
                                    child: Row(
                                      children: [
                                        Expanded(
                                          flex: 35,
                                          child: RetroOutlinedButton(
                                            label: 'Skip tutorial',
                                            onPressed: onSkip,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          flex: 65,
                                          child: PixelYellowButton(
                                            label: _nextLesson == null
                                                ? 'ALL LESSONS DONE'
                                                : 'START LESSON $_nextLesson',
                                            onPressed: _nextLesson == null
                                                ? null
                                                : () => onOpenLesson(
                                                    _nextLesson!,
                                                  ),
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
        ),
      ),
    );
  }
}

class _TrailHeader extends StatelessWidget {
  const _TrailHeader({required this.completedCount, required this.onBack});

  final int completedCount;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 500;
        final gap = compact ? 4.0 : 8.0;
        final iconSize = compact ? 22.0 : 28.0;

        Widget fittedLabel(String text, TextStyle style, double width) {
          return SizedBox(
            width: width,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(text, style: style),
            ),
          );
        }

        return Row(
          children: [
            SizedBox(
              width: iconSize,
              height: iconSize,
              child: BackTile(
                onPressed: onBack,
                hitTargetOffset: compact ? const Offset(-7, 0) : Offset.zero,
              ),
            ),
            SizedBox(width: gap),
            fittedLabel(
              'CODENECT',
              TextStyle(
                color: Colors.white,
                fontSize: compact ? 11 : 14,
                fontWeight: FontWeight.w900,
                letterSpacing: compact ? 0.4 : 1,
              ),
              compact ? 56 : 90,
            ),
            SizedBox(width: gap),
            fittedLabel(
              '/ TUTORIAL TRAIL',
              TextStyle(
                color: ComputerColors.purpleLight,
                fontSize: compact ? 7 : 9,
                fontWeight: FontWeight.w700,
                letterSpacing: compact ? 0 : 0.5,
              ),
              compact ? 61 : 140,
            ),
            const Spacer(),
            fittedLabel(
              'PLAYER_01',
              TextStyle(
                color: const Color(0xFFE9E3FF),
                fontSize: compact ? 7 : 9,
                fontWeight: FontWeight.w700,
                letterSpacing: compact ? 0 : 0.8,
              ),
              compact ? 40 : 65,
            ),
            SizedBox(width: gap),
            Container(
              width: compact ? 52 : 80,
              height: compact ? 24 : 28,
              padding: EdgeInsets.symmetric(horizontal: compact ? 4 : 8),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border.all(
                  color: ComputerColors.purpleBorder,
                  width: 2,
                ),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '$completedCount / 9 DONE',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: compact ? 7 : 8,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
            SizedBox(width: gap),
            Container(
              width: compact ? 24 : 36,
              height: compact ? 24 : 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: ComputerColors.purpleBackground,
                border: Border.all(
                  color: ComputerColors.purpleBorder,
                  width: 2,
                ),
              ),
              // TODO: Add sun/theme action.
              child: Icon(
                Icons.wb_sunny_outlined,
                color: ComputerColors.purpleLight,
                size: compact ? 14 : 20,
              ),
            ),
          ],
        );
      },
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
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: ComputerColors.purpleBackground,
        border: Border.all(color: ComputerColors.purpleBorder, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            part.label,
            style: const TextStyle(
              color: ComputerColors.purpleLight,
              fontSize: 9,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              part.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Column(
              children: [
                for (var index = 0; index < part.lessons.length; index++) ...[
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
                  if (index < part.lessons.length - 1)
                    const SizedBox(height: 8),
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
    final textColor = current
        ? ComputerColors.yellow
        : unlocked || completed
        ? const Color(0xFFD8CEF8)
        : const Color(0xFF77718A);
    final borderColor = current
        ? ComputerColors.yellow
        : ComputerColors.purpleBorder;

    return Material(
      color: current ? const Color(0xFF2A1B3F) : const Color(0xFF120A26),
      child: InkWell(
        onTap: unlocked || completed ? () => onTap(lesson.number) : null,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            border: Border.all(color: borderColor, width: 2),
          ),
          child: Row(
            children: [
              Text(
                '${lesson.number}',
                style: TextStyle(
                  color: current
                      ? ComputerColors.yellow
                      : unlocked || completed
                      ? ComputerColors.purpleLight
                      : const Color(0xFF77718A),
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    lesson.title,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              if (completed)
                const Icon(Icons.check, color: ComputerColors.green, size: 14)
              else if (!unlocked) ...[
                const SizedBox(width: 4),
                const Icon(
                  Icons.lock_outline,
                  color: Color(0xFFAAA2C0),
                  size: 14,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
