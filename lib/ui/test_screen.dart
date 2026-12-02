import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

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
      builder: (context) => _TestFeedbackDialog(title: title),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                            child: Column(
                              children: [
                                SizedBox(
                                  height: 38,
                                  child: ComputerHeader(
                                    rightLabel:
                                        '/ LESSON ${widget.lesson.number} TEST',
                                    onBack: widget.onExit,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Expanded(
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Expanded(
                                        flex: 40,
                                        child: _QuestionPanel(
                                          lessonNumber: widget.lesson.number,
                                          index: currentIndex,
                                          total: widget.lesson.questions.length,
                                          question: _question,
                                          answeredCorrectly: _answeredCorrectly,
                                          score: _score,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        flex: 60,
                                        child: Column(
                                          children: [
                                            for (
                                              var index = 0;
                                              index < _question.options.length;
                                              index++
                                            ) ...[
                                              Expanded(
                                                child: _TestOption(
                                                  letter: String.fromCharCode(
                                                    97 + index,
                                                  ),
                                                  text:
                                                      _question.options[index],
                                                  selected:
                                                      !_answeredCorrectly &&
                                                      selectedIndex == index,
                                                  correct:
                                                      _answeredCorrectly &&
                                                      index ==
                                                          _question
                                                              .correctIndex,
                                                  onTap: _answeredCorrectly
                                                      ? null
                                                      : () => setState(
                                                          () => selectedIndex =
                                                              index,
                                                        ),
                                                ),
                                              ),
                                              if (index <
                                                  _question.options.length - 1)
                                                const SizedBox(height: 8),
                                            ],
                                            if (_answeredCorrectly) ...[
                                              const SizedBox(height: 8),
                                              const _CorrectFeedback(),
                                            ],
                                            const SizedBox(height: 10),
                                            SizedBox(
                                              height: 52,
                                              width: double.infinity,
                                              child: PixelYellowButton(
                                                label: _answeredCorrectly
                                                    ? currentIndex ==
                                                              widget
                                                                      .lesson
                                                                      .questions
                                                                      .length -
                                                                  1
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
                              ],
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

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF2A1B52),
        border: Border.all(color: ComputerColors.purpleBorder, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'LESSON $lessonNumber · TEST',
            style: const TextStyle(
              color: ComputerColors.purpleLight,
              fontSize: 9,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'QUESTION ${index + 1} / $total',
            style: GoogleFonts.pressStart2p(
              color: ComputerColors.yellow,
              fontSize: 9,
            ),
          ),
          const SizedBox(height: 7),
          ClipRect(
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 5,
              backgroundColor: ComputerColors.codeBackground,
              valueColor: const AlwaysStoppedAnimation(ComputerColors.yellow),
            ),
          ),
          Expanded(
            child: Center(
              child: Text(
                question.text,
                textAlign: TextAlign.center,
                softWrap: true,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  height: 1.35,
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
    const hintStyle = TextStyle(
      color: Color(0xFFD8CEF8),
      fontSize: 10,
      height: 1.25,
    );

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: ComputerColors.codeBackground,
        border: Border.all(color: ComputerColors.purpleBorder, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            answeredCorrectly ? 'SCORE' : 'HINT',
            style: const TextStyle(
              color: ComputerColors.purpleLight,
              fontSize: 8,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 3),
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
                  style: const TextStyle(
                    color: ComputerColors.green,
                    fontFamily: 'monospace',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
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
    return Material(
      color: correct
          ? const Color(0xFF123524)
          : ComputerColors.purpleBackground,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            border: Border.all(
              color: correct
                  ? ComputerColors.green
                  : selected
                  ? ComputerColors.yellow
                  : ComputerColors.purpleBorder,
              width: 2,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: correct
                      ? ComputerColors.green
                      : selected
                      ? ComputerColors.yellow
                      : ComputerColors.codeBackground,
                  border: Border.all(
                    color: correct
                        ? ComputerColors.green
                        : selected
                        ? ComputerColors.yellow
                        : ComputerColors.purpleBorder,
                    width: 2,
                  ),
                ),
                child: Text(
                  letter,
                  style: TextStyle(
                    color: correct || selected
                        ? ComputerColors.purpleBackground
                        : ComputerColors.purpleLight,
                    fontFamily: 'monospace',
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  text,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  softWrap: true,
                  style: TextStyle(
                    color: correct
                        ? Colors.white
                        : selected
                        ? ComputerColors.yellow
                        : Colors.white,
                    fontFamily: 'monospace',
                    fontSize: 14,
                  ),
                ),
              ),
            ],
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
      height: 34,
      width: double.infinity,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: ComputerColors.codeBackground,
        border: Border.all(color: ComputerColors.green, width: 2),
      ),
      child: const Text(
        'CORRECT!',
        style: TextStyle(
          color: ComputerColors.green,
          fontFamily: 'monospace',
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _TestFeedbackDialog extends StatelessWidget {
  const _TestFeedbackDialog({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 340,
          maxHeight: MediaQuery.sizeOf(context).height * 0.8,
        ),
        child: SingleChildScrollView(
          child: Container(
            width: 320,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: ComputerColors.purpleBackground,
              border: Border.all(color: ComputerColors.purpleBorder, width: 2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(
                    Icons.info_outline,
                    color: Colors.white,
                    size: 23,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.pressStart2p(
                    color: Colors.white,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 38,
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4A7BFF),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      'TRY AGAIN',
                      style: GoogleFonts.pressStart2p(fontSize: 8),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
