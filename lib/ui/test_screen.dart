import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/tutorial_data.dart';
import 'computer_widgets.dart';

const kAfterTestLabel = 'CONTINUE';

class TestScreen extends StatefulWidget {
  const TestScreen({
    super.key,
    required this.lesson,
    required this.onPassed,
    required this.onExit,
    this.onPause,
  });

  final TutorialLesson lesson;
  final void Function(int score) onPassed;
  final VoidCallback onExit;
  final VoidCallback? onPause;

  @override
  State<TestScreen> createState() => _TestScreenState();
}

class _TestScreenState extends State<TestScreen> {
  int currentIndex = 0;
  int? selectedIndex;
  int _score = 0;
  bool _answeredCorrectly = false;
  late List<bool> _firstTry;

  @override
  void initState() {
    super.initState();
    _resetQuiz();
  }

  @override
  void didUpdateWidget(covariant TestScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lesson.number != widget.lesson.number) {
      _resetQuiz();
    }
  }

  void _resetQuiz() {
    currentIndex = 0;
    selectedIndex = null;
    _score = 0;
    _answeredCorrectly = false;
    _firstTry = List<bool>.filled(widget.lesson.questions.length, true);
  }

  TestQuestion get _question => widget.lesson.questions[currentIndex];

  Future<void> _checkAnswer() async {
    if (_answeredCorrectly) {
      if (currentIndex == widget.lesson.questions.length - 1) {
        // TODO: Open the Level 1 task screen here instead of returning to trail.
        widget.onPassed(_score);
      } else {
        setState(() {
          currentIndex++;
          selectedIndex = null;
          _answeredCorrectly = false;
        });
      }
      return;
    }

    final selection = selectedIndex;
    if (selection == null) {
      _firstTry[currentIndex] = false;
      await _showPopup('NO ANSWER');
      return;
    }

    if (selection != _question.correctIndex) {
      _firstTry[currentIndex] = false;
      await _showPopup('WRONG ANSWER');
      if (mounted) setState(() => selectedIndex = null);
      return;
    }

    setState(() {
      _answeredCorrectly = true;
      if (_firstTry[currentIndex]) _score++;
    });
    // TODO: Show question.explanation in a future answer-feedback state.
  }

  Future<void> _showPopup(String title) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      builder: (context) => ComputerMessageDialog(
        title: title,
        message: title == 'NO ANSWER'
            ? 'Pick one of the answers first.'
            : 'Read the hint and try another answer.',
        icon: title == 'NO ANSWER' ? Icons.touch_app_outlined : Icons.close,
        action: 'TRY AGAIN',
        onPressed: () => Navigator.of(context).pop(),
      ),
    );
  }

  bool get _isLastQuestion =>
      currentIndex == widget.lesson.questions.length - 1;

  @override
  Widget build(BuildContext context) {
    final question = _question;
    return PopScope<void>(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && widget.onPause == null) widget.onExit();
      },
      child: Focus(
        autofocus: true,
        onKeyEvent: (node, event) {
          if (event is KeyDownEvent &&
              event.logicalKey == LogicalKeyboardKey.escape) {
            (widget.onPause ?? widget.onExit)();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: ComputerFrame(
          label: 'LESSON ${widget.lesson.number} TEST',
          onBack: widget.onExit,
          trailing: Text(
            widget.lesson.title.toUpperCase(),
            style: computerPixel(8, ComputerColors.label, height: 1),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 330,
                child: _QuestionPanel(
                  lessonNumber: widget.lesson.number,
                  index: currentIndex,
                  total: widget.lesson.questions.length,
                  question: question,
                  answeredCorrectly: _answeredCorrectly,
                  score: _score,
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'CHOOSE AN ANSWER',
                      style: computerPixel(7, ComputerColors.soft, height: 1),
                    ),
                    const SizedBox(height: 10),
                    for (
                      var index = 0;
                      index < question.options.length;
                      index++
                    ) ...[
                      if (index > 0) const SizedBox(height: 8),
                      Expanded(
                        child: _TestOption(
                          letter: String.fromCharCode(65 + index),
                          text: question.options[index],
                          selected:
                              !_answeredCorrectly && selectedIndex == index,
                          correct:
                              _answeredCorrectly &&
                              index == question.correctIndex,
                          onTap: _answeredCorrectly
                              ? null
                              : () => setState(() => selectedIndex = index),
                        ),
                      ),
                    ],
                    if (_answeredCorrectly) ...[
                      const SizedBox(height: 8),
                      const _CorrectFeedback(),
                    ],
                    const SizedBox(height: 14),
                    SizedBox(
                      height: ComputerActionRow.height,
                      child: ComputerPrimaryButton(
                        label: _answeredCorrectly
                            ? _isLastQuestion
                                  ? kAfterTestLabel
                                  : 'NEXT QUESTION'
                            : 'CHECK ANSWER',
                        onPressed: _checkAnswer,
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
  }
}

class _QuestionPanel extends StatelessWidget {
  const _QuestionPanel({
    required this.lessonNumber,
    required this.index,
    required this.total,
    required this.question,
    required this.answeredCorrectly,
    required this.score,
  });

  final int lessonNumber;
  final int index;
  final int total;
  final TestQuestion question;
  final bool answeredCorrectly;
  final int score;

  @override
  Widget build(BuildContext context) {
    final progress = (index + 1) / total;

    return ComputerPanel(
      color: ComputerColors.window,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ComputerSectionLabel('LESSON $lessonNumber · TEST', size: 7),
                const SizedBox(height: 9),
                Text(
                  'QUESTION ${index + 1} / $total',
                  style: computerPixel(10, ComputerColors.yellow, height: 1),
                ),
                const SizedBox(height: 10),
                Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: ComputerColors.strip,
                    border: Border.all(color: ComputerColors.divider),
                  ),
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: progress,
                    heightFactor: 1,
                    child: const ColoredBox(color: ComputerColors.yellow),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: ComputerCenteredScroll(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    question.text,
                    textAlign: TextAlign.center,
                    style: computerBody(
                      16,
                      ComputerColors.text,
                      weight: FontWeight.w700,
                      height: 1.4,
                    ),
                  ),
                ),
              ),
            ),
          ),
          _HintOrScoreBox(
            answeredCorrectly: answeredCorrectly,
            hint: question.hint,
            score: score,
            total: total,
          ),
        ],
      ),
    );
  }
}

class _HintOrScoreBox extends StatelessWidget {
  const _HintOrScoreBox({
    required this.answeredCorrectly,
    required this.hint,
    required this.score,
    required this.total,
  });

  final bool answeredCorrectly;
  final String hint;
  final int score;
  final int total;

  @override
  Widget build(BuildContext context) {
    final hintStyle = computerBody(11, ComputerColors.body, height: 1.4);

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 9, 14, 10),
      decoration: const BoxDecoration(
        color: ComputerColors.strip,
        border: Border(top: BorderSide(color: ComputerColors.divider)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            answeredCorrectly ? 'SCORE' : 'HINT',
            style: computerPixel(7, ComputerColors.label, height: 1),
          ),
          const SizedBox(height: 7),
          // Keep the box the same height when the hint turns into the score.
          Stack(
            alignment: Alignment.topLeft,
            children: [
              if (answeredCorrectly)
                ExcludeSemantics(
                  child: Opacity(
                    opacity: 0,
                    child: Text(hint, style: hintStyle),
                  ),
                ),
              if (answeredCorrectly)
                Text(
                  '$score / $total',
                  style: computerCode(
                    12,
                    ComputerColors.green,
                    weight: FontWeight.w700,
                    height: 1.3,
                  ),
                )
              else
                Text(hint, style: hintStyle),
            ],
          ),
        ],
      ),
    );
  }
}

class _TestOption extends StatelessWidget {
  const _TestOption({
    required this.letter,
    required this.text,
    required this.selected,
    required this.correct,
    required this.onTap,
  });

  final String letter;
  final String text;
  final bool selected;
  final bool correct;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final accent = correct
        ? ComputerColors.green
        : selected
        ? ComputerColors.yellow
        : null;

    return ComputerPanel(
      color: correct
          ? ComputerColors.greenFill
          : selected
          ? ComputerColors.raised
          : ComputerColors.card,
      borderColor: accent ?? ComputerColors.border,
      corners: accent == null,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          hoverColor: ComputerColors.raised,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: accent ?? ComputerColors.strip,
                    border: Border.all(color: accent ?? ComputerColors.divider),
                  ),
                  child: Text(
                    letter,
                    style: computerPixel(
                      9,
                      accent == null
                          ? ComputerColors.soft
                          : ComputerColors.onTile,
                      height: 1,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    text,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: computerCode(
                      13,
                      selected ? ComputerColors.yellow : ComputerColors.text,
                      height: 1.35,
                    ),
                  ),
                ),
                if (correct)
                  const Icon(
                    Icons.check_circle,
                    color: ComputerColors.green,
                    size: 18,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CorrectFeedback extends StatelessWidget {
  const _CorrectFeedback();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 32,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: ComputerColors.strip,
        border: Border.all(color: ComputerColors.green),
      ),
      child: Text(
        'CORRECT!',
        style: computerPixel(9, ComputerColors.green, height: 1),
      ),
    );
  }
}
