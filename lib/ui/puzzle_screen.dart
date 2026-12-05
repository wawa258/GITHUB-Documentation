import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/l1_t1_puzzle_data.dart';
import '../models/puzzle_progress.dart';
import 'l1_puzzle_theme.dart';

class PuzzleScreen<P extends PuzzleProgress<P>> extends StatefulWidget {
  const PuzzleScreen({
    super.key,
    required this.data,
    required this.progress,
    required this.onProgressChanged,
    required this.onDone,
    this.onPause,
  });

  final PuzzleData data;
  final P progress;
  final Future<void> Function(P) onProgressChanged;
  final VoidCallback onDone;
  final VoidCallback? onPause;

  @override
  State<PuzzleScreen<P>> createState() => _PuzzleScreenState<P>();
}

class _PuzzleScreenState<P extends PuzzleProgress<P>>
    extends State<PuzzleScreen<P>> {
  final _focusNode = FocusNode(debugLabel: 'C puzzle');
  late final List<String?> _answers;
  Set<int> _wrongBlanks = {};
  Set<int> _lockedBlanks = {};
  bool _checked = false;
  bool _completed = false;
  bool _checking = false;
  bool _hintShown = false;
  String? _selectedChoice;
  bool _wrongChoice = false;
  bool _bugFound = false;
  int? _lastWrongLine;
  int _wrongClicks = 0;
  String? _bugFeedback;
  int _score = 0;
  int _attempts = 0;
  String? _saveError;

  PuzzleData get data => widget.data;
  bool get _isDragMode => data.mode == PuzzleMode.drag;
  bool get _isFindBugMode => data.mode == PuzzleMode.findBug;
  bool get _usesChoices =>
      data.mode == PuzzleMode.predictOutput || _isFindBugMode;

  @override
  void initState() {
    super.initState();
    _answers = List<String?>.filled(data.blanks.length, null);
    _score = widget.progress.score;
    _attempts = widget.progress.attempts;
    _wrongClicks = widget.progress.wrongClicks;
    _completed = widget.progress.completed;
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  List<String> get _pool {
    if (_isDragMode && !data.removeFromPool) return data.chips;
    return data.chips.where((chip) => !_answers.contains(chip)).toList();
  }

  Future<void> _saveProgress({
    required int score,
    required int attempts,
    required bool completed,
    int? wrongClicks,
  }) async {
    final next = widget.progress.copyWith(
      completed: completed,
      score: score,
      attempts: attempts,
      wrongClicks: wrongClicks,
    );
    try {
      await widget.onProgressChanged(next);
      if (mounted) {
        setState(() {
          _score = score;
          _attempts = attempts;
          _completed = completed;
          _saveError = null;
        });
      }
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: '${data.id} puzzle',
          context: ErrorDescription('while saving puzzle progress'),
        ),
      );
      if (mounted) setState(() => _saveError = 'Progress could not be saved.');
      rethrow;
    }
  }

  void _fillFirstEmpty(String chip) {
    if (_answers.contains(chip) || _completed || _checking) return;
    final index = _answers.indexOf(null);
    if (index >= 0) _place(index, chip);
  }

  void _place(int index, String chip) {
    if (_completed ||
        _checking ||
        _wrongBlanks.contains(index) ||
        _lockedBlanks.contains(index)) {
      return;
    }
    setState(() {
      final current = _answers[index];
      final sourceIndex = _answers.indexOf(chip);
      if (sourceIndex == index) return;
      if (sourceIndex >= 0) {
        if (current == null) return;
        _answers[sourceIndex] = current;
      }
      _answers[index] = chip;
      _checked = false;
      _wrongBlanks = {};
    });
  }

  void _clear(int index) {
    if (_completed ||
        _checking ||
        _wrongBlanks.contains(index) ||
        _lockedBlanks.contains(index)) {
      return;
    }
    if (_answers[index] == null) return;
    setState(() {
      _answers[index] = null;
      _checked = false;
      _wrongBlanks = {};
    });
  }

  Future<void> _showIncompleteDialog() async {
    await showDialog<void>(
      context: context,
      builder: (context) => _PuzzlePopup(
        icon: 'ⓘ',
        title: 'FINISH THE TASK',
        action: 'Answer',
        onPressed: () => Navigator.pop(context),
      ),
    );
  }

  Future<void> _showWrongDialog() async {
    final retry = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _PuzzlePopup(
        icon: 'ⓘ',
        title: 'WRONG ANSWER',
        detail: '-${data.wrongAnswerPenalty}',
        action: 'Try Again',
        onPressed: () => Navigator.pop(context, true),
      ),
    );
    if (!mounted || retry != true) return;
    setState(() {
      for (final index in _wrongBlanks) {
        _answers[index] = null;
      }
      _wrongBlanks = {};
      _selectedChoice = null;
      _wrongChoice = false;
      _checking = false;
    });
  }

  void _selectChoice(String choice) {
    if (_checking || _completed || (_isFindBugMode && !_bugFound)) return;
    setState(() {
      _selectedChoice = choice;
      _wrongChoice = false;
      _checked = false;
    });
  }

  Future<void> _selectBugLine(int lineNumber) async {
    if (_checking || _completed || _bugFound) return;
    if (lineNumber == data.bugLine) {
      setState(() {
        _bugFound = true;
        _lastWrongLine = null;
        _bugFeedback = 'BUG FOUND. Choose the correct fix.';
      });
      return;
    }

    final previousWrongClicks = _wrongClicks;
    final nextWrongClicks = previousWrongClicks + 1;
    setState(() {
      _checking = true;
      _lastWrongLine = lineNumber;
      _wrongClicks = nextWrongClicks;
      _bugFeedback = 'Wrong line. -${data.wrongAnswerPenalty} point.';
      _saveError = null;
    });
    try {
      await _saveProgress(
        score: _score,
        attempts: _attempts,
        completed: false,
        wrongClicks: nextWrongClicks,
      );
    } catch (_) {
      if (mounted) {
        setState(() {
          _wrongClicks = previousWrongClicks;
          _checking = false;
        });
      }
      return;
    }
    if (mounted) setState(() => _checking = false);
  }

  Future<void> _submit() async {
    if (_checking || _completed) return;
    if (_isFindBugMode && !_bugFound) {
      await showDialog<void>(
        context: context,
        builder: (context) => _PuzzlePopup(
          icon: 'ⓘ',
          title: 'FIND THE BUG FIRST',
          detail: 'Click the faulty code line to reveal the fixes.',
          action: 'Find the bug',
          onPressed: () => Navigator.pop(context),
        ),
      );
      return;
    }
    if (_usesChoices
        ? _selectedChoice == null
        : _answers.any((answer) => answer == null)) {
      await _showIncompleteDialog();
      return;
    }

    setState(() {
      _checking = true;
      _checked = true;
      _saveError = null;
    });

    final isCorrect = _usesChoices
        ? data.isCorrectChoice(_selectedChoice)
        : data.isCorrect(_answers);
    if (isCorrect) {
      try {
        await _saveProgress(
          score:
              _score +
              (_isFindBugMode
                  ? math.max(0, data.reward - _wrongClicks).toInt()
                  : data.reward),
          attempts: _attempts + 1,
          completed: true,
          wrongClicks: _wrongClicks,
        );
      } catch (_) {
        if (mounted) {
          setState(() {
            _checking = false;
            _checked = false;
            _wrongBlanks = {};
            _lockedBlanks = {};
            _wrongChoice = false;
          });
        }
        return;
      }
      return;
    }

    final wrong = _usesChoices
        ? <int>{}
        : <int>{
            for (var index = 0; index < data.answers.length; index++)
              if (_answers[index] != data.answers[index]) index,
          };
    final nextScore = _isFindBugMode
        ? _score
        : math.max(0, _score - data.wrongAnswerPenalty).toInt();
    final nextAttempts = _attempts + 1;
    final nextWrongClicks = _isFindBugMode ? _wrongClicks + 1 : _wrongClicks;
    setState(() {
      _wrongBlanks = wrong;
      _wrongChoice = _usesChoices;
      _wrongClicks = nextWrongClicks;
      _lockedBlanks = {
        for (var index = 0; index < _answers.length; index++)
          if (!wrong.contains(index)) index,
      };
      _saveError = null;
    });
    try {
      await _saveProgress(
        score: nextScore,
        attempts: nextAttempts,
        completed: false,
        wrongClicks: nextWrongClicks,
      );
    } catch (_) {
      if (mounted) {
        setState(() {
          _wrongClicks = nextWrongClicks - (_isFindBugMode ? 1 : 0);
          _checking = false;
          _checked = false;
          _wrongBlanks = {};
          _lockedBlanks = {};
          _wrongChoice = false;
        });
      }
      return;
    }
    if (mounted) await _showWrongDialog();
  }

  Future<void> _showHint() async {
    if (_checking || _completed) return;
    if (!_hintShown && data.hintPenalty > 0) {
      final nextScore = math.max(0, _score - data.hintPenalty).toInt();
      try {
        await _saveProgress(
          score: nextScore,
          attempts: _attempts,
          completed: false,
        );
      } catch (_) {
        return;
      }
    }
    _hintShown = true;
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: L1PuzzleTheme.popup,
        title: Text('HINT', style: _pixelTitleStyle(13)),
        content: Text(
          data.hint,
          style: const TextStyle(color: L1PuzzleTheme.text, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('GOT IT'),
          ),
        ],
      ),
    );
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape) {
      (widget.onPause ?? widget.onDone)();
      return KeyEventResult.handled;
    }
    if (event is KeyDownEvent &&
        (event.logicalKey == LogicalKeyboardKey.enter ||
            event.logicalKey == LogicalKeyboardKey.numpadEnter)) {
      if (_completed) {
        widget.onDone();
      } else {
        _submit();
      }
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: true,
      focusNode: _focusNode,
      onKeyEvent: _onKey,
      child: Material(
        color: L1PuzzleTheme.background,
        child: CustomPaint(
          painter: const _GridPainter(),
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact =
                    constraints.maxHeight < 420 || constraints.maxWidth < 620;
                final stackedLayout = constraints.maxWidth < 560;
                final padding = compact ? 12.0 : 18.0;
                final stackedPanelHeight = math
                    .min(420.0, constraints.maxHeight * 0.54)
                    .clamp(280.0, 420.0);
                return Padding(
                  padding: EdgeInsets.all(padding),
                  child: Column(
                    children: [
                      _header(compact),
                      SizedBox(height: compact ? 8 : 14),
                      Expanded(
                        child: stackedLayout
                            ? SingleChildScrollView(
                                child: Column(
                                  children: [
                                    SizedBox(
                                      width: double.infinity,
                                      height: stackedPanelHeight,
                                      child: _editor(compact),
                                    ),
                                    SizedBox(height: compact ? 12 : 18),
                                    SizedBox(
                                      width: double.infinity,
                                      height: stackedPanelHeight,
                                      child: _completed
                                          ? _explanations(compact)
                                          : _puzzlePanel(compact),
                                    ),
                                  ],
                                ),
                              )
                            : Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(
                                    flex: _completed ? 52 : 54,
                                    child: _editor(compact),
                                  ),
                                  SizedBox(width: compact ? 12 : 20),
                                  Expanded(
                                    flex: _completed ? 48 : 46,
                                    child: _completed
                                        ? _explanations(compact)
                                        : _puzzlePanel(compact),
                                  ),
                                ],
                              ),
                      ),
                      if (_saveError != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          _saveError!,
                          style: const TextStyle(color: L1PuzzleTheme.red),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(bool compact) => Padding(
    padding: EdgeInsets.only(right: widget.onPause == null ? 0 : 60),
    child: SizedBox(
      height: compact ? 38 : 48,
      child: Row(
        children: [
          Container(
            width: compact ? 32 : 40,
            height: compact ? 32 : 40,
            alignment: Alignment.center,
            color: L1PuzzleTheme.lavender,
            child: Text(
              '<>',
              style: TextStyle(
                color: L1PuzzleTheme.background,
                fontFamily: 'monospace',
                fontWeight: FontWeight.w900,
                fontSize: compact ? 17 : 20,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text('CODENECT', style: _pixelTitleStyle(compact ? 9 : 12)),
          SizedBox(width: compact ? 8 : 16),
          if (_completed)
            _rewardBadge(compact)
          else if (_isFindBugMode)
            _badge('FIND THE BUG')
          else if (_isDragMode && !compact)
            _badge('DRAG THE ANSWER'),
          const Spacer(),
          Flexible(
            child: Text(
              compact ? data.id : data.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: L1PuzzleTheme.muted, fontSize: 10),
            ),
          ),
          SizedBox(width: compact ? 2 : 8),
          IconButton(
            tooltip: 'Return to room',
            onPressed: widget.onDone,
            icon: const Icon(Icons.close, color: L1PuzzleTheme.lavender),
            style: IconButton.styleFrom(
              side: const BorderSide(color: L1PuzzleTheme.lavender),
              shape: const RoundedRectangleBorder(),
              minimumSize: Size.square(compact ? 34 : 48),
              padding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _rewardBadge(bool compact) => Container(
    constraints: BoxConstraints(minWidth: compact ? 72 : 140),
    padding: EdgeInsets.symmetric(
      horizontal: compact ? 6 : 14,
      vertical: compact ? 5 : 8,
    ),
    decoration: BoxDecoration(
      color: L1PuzzleTheme.chip,
      border: Border.all(color: L1PuzzleTheme.border),
    ),
    child: TweenAnimationBuilder<int>(
      tween: IntTween(begin: 0, end: data.reward),
      duration: const Duration(milliseconds: 700),
      builder: (context, amount, child) => Text(
        '+ $amount',
        style: const TextStyle(
          color: L1PuzzleTheme.text,
          fontFamily: 'monospace',
          fontWeight: FontWeight.bold,
        ),
      ),
    ),
  );

  Widget _badge(String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    decoration: BoxDecoration(
      color: L1PuzzleTheme.chip,
      border: Border.all(color: L1PuzzleTheme.border),
    ),
    child: Text(
      label,
      style: const TextStyle(
        color: L1PuzzleTheme.codeBlue,
        fontFamily: 'monospace',
        fontSize: 9,
      ),
    ),
  );

  Widget _editor(bool compact) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final longestLine = <int>[
          ...data.fixedLines.values.map((line) => line.length),
          ...data.blanks.map(
            (blank) => blank.before.length + 10 + blank.after.length,
          ),
        ].reduce((left, right) => left > right ? left : right);
        final maximumTextSize = compact ? 13.0 : 16.0;
        final textSize = math
            .min(
              maximumTextSize,
              (constraints.maxWidth - 56) / (longestLine * 0.62),
            )
            .clamp(10.0, maximumTextSize);
        return Container(
          decoration: BoxDecoration(
            color: L1PuzzleTheme.editor,
            border: Border.all(color: L1PuzzleTheme.border, width: 2),
          ),
          child: Column(
            children: [
              Container(
                height: compact ? 28 : 34,
                color: L1PuzzleTheme.panelHeader,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  children: [
                    Text(
                      data.fileName,
                      style: TextStyle(
                        color: L1PuzzleTheme.text,
                        fontFamily: 'monospace',
                        fontSize: compact ? 9 : 11,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'C / PUZZLE EDITOR',
                      style: TextStyle(
                        color: L1PuzzleTheme.codeBlue,
                        fontFamily: 'monospace',
                        fontSize: compact ? 7 : 9,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(12, compact ? 14 : 22, 8, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (
                                  var line = 1;
                                  line <= data.lineCount;
                                  line++
                                ) ...[
                                  _codeLine(line, textSize),
                                  SizedBox(height: compact ? 10 : 16),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_completed) _completionStrip(compact),
            ],
          ),
        );
      },
    );
  }

  Widget _codeLine(int lineNumber, double fontSize) {
    final blankIndex = data.blanks.indexWhere(
      (blank) => blank.line == lineNumber,
    );
    final fixedLine = data.fixedLines[lineNumber];
    final color = lineNumber == 2 ? L1PuzzleTheme.text : L1PuzzleTheme.codeBlue;
    final codeLine = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 24,
          child: Text(
            '$lineNumber',
            style: TextStyle(
              color: L1PuzzleTheme.muted,
              fontFamily: 'monospace',
              fontSize: fontSize - 2,
            ),
          ),
        ),
        if (fixedLine != null)
          Text(
            fixedLine,
            maxLines: 1,
            softWrap: false,
            style: TextStyle(
              color: color,
              fontFamily: 'monospace',
              fontSize: fontSize,
            ),
          )
        else if (blankIndex >= 0)
          _blankCode(blankIndex, fontSize)
        else
          SizedBox(height: fontSize * 1.4),
      ],
    );
    if (!_isFindBugMode) return codeLine;

    final isCorrectLine = _bugFound && lineNumber == data.bugLine;
    final isWrongLine = lineNumber == _lastWrongLine;
    return InkWell(
      key: ValueKey('bug-line-$lineNumber'),
      onTap: _checking || _completed || _bugFound
          ? null
          : () => _selectBugLine(lineNumber),
      child: Container(
        constraints: const BoxConstraints(minHeight: 32),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
        decoration: BoxDecoration(
          color: isCorrectLine
              ? L1PuzzleTheme.green.withValues(alpha: 0.13)
              : isWrongLine
              ? L1PuzzleTheme.red.withValues(alpha: 0.12)
              : Colors.transparent,
          border: isCorrectLine
              ? const Border(
                  left: BorderSide(color: L1PuzzleTheme.green, width: 2),
                )
              : isWrongLine
              ? const Border(
                  left: BorderSide(color: L1PuzzleTheme.red, width: 2),
                )
              : null,
        ),
        child: codeLine,
      ),
    );
  }

  Widget _blankCode(int index, double fontSize) {
    final blank = data.blanks[index];
    final value = _answers[index];
    final color = _wrongBlanks.contains(index)
        ? L1PuzzleTheme.red
        : _lockedBlanks.contains(index) || _completed
        ? L1PuzzleTheme.green
        : L1PuzzleTheme.codeBlue;
    return RichText(
      maxLines: 1,
      softWrap: false,
      text: TextSpan(
        style: TextStyle(
          color: L1PuzzleTheme.codeBlue,
          fontFamily: 'monospace',
          fontSize: fontSize,
        ),
        children: [
          TextSpan(text: blank.before),
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: _answerBlankTarget(index, value, color, fontSize),
          ),
          TextSpan(text: blank.after),
        ],
      ),
    );
  }

  Widget _answerBlankTarget(
    int index,
    String? value,
    Color color,
    double fontSize,
  ) {
    final target = DragTarget<String>(
      onWillAcceptWithDetails: (details) {
        return _isDragMode &&
            !_completed &&
            !_checking &&
            !_wrongBlanks.contains(index) &&
            !_lockedBlanks.contains(index) &&
            (_answers[index] != null ||
                !_answers.asMap().entries.any(
                  (entry) => entry.key != index && entry.value == details.data,
                ));
      },
      onAcceptWithDetails: (details) => _place(index, details.data),
      builder: (context, candidates, rejected) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: value == null ? null : () => _clear(index),
        child: Container(
          key: ValueKey('answer-blank-$index'),
          constraints: const BoxConstraints(minWidth: 62),
          padding: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            border:
                _wrongBlanks.contains(index) ||
                    _lockedBlanks.contains(index) ||
                    _completed
                ? Border.all(color: color, width: 1.2)
                : Border(
                    bottom: BorderSide(color: color, width: 1.2),
                    top: candidates.isNotEmpty
                        ? const BorderSide(
                            color: L1PuzzleTheme.lavender,
                            width: 1,
                          )
                        : BorderSide.none,
                  ),
          ),
          child: Text(
            value ?? '__________',
            style: TextStyle(
              color: value == null || _wrongBlanks.contains(index)
                  ? color
                  : L1PuzzleTheme.codeBlue,
              fontFamily: 'monospace',
              fontSize: fontSize,
            ),
          ),
        ),
      ),
    );
    return target;
  }

  Widget _puzzlePanel(bool compact) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(switch (data.mode) {
        PuzzleMode.drag => 'Drag the Answer',
        PuzzleMode.click => 'Click the Answer',
        PuzzleMode.predictOutput => 'Predict the Output',
        PuzzleMode.findBug => 'Find the bug',
      }, style: _pixelTitleStyle(compact ? 9 : 12)),
      SizedBox(height: compact ? 6 : 10),
      Text(
        data.instruction,
        style: TextStyle(
          color: L1PuzzleTheme.muted,
          fontSize: compact ? 11 : 14,
          height: 1.45,
        ),
      ),
      SizedBox(height: compact ? 8 : 14),
      Expanded(
        child: switch (data.mode) {
          PuzzleMode.predictOutput => _predictionChoices(compact),
          PuzzleMode.findBug => _bugContent(compact),
          _ => SingleChildScrollView(
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var index = 0; index < _pool.length; index++)
                  _answerChip(
                    _pool[index],
                    compact,
                    keySuffix:
                        _pool.indexOf(_pool[index]) ==
                            _pool.lastIndexOf(_pool[index])
                        ? ''
                        : '-$index',
                  ),
              ],
            ),
          ),
        },
      ),
      Row(
        children: [
          TextButton.icon(
            onPressed: _showHint,
            icon: const Icon(
              Icons.diamond_outlined,
              size: 14,
              color: L1PuzzleTheme.lavender,
            ),
            label: const Text('Hint'),
          ),
          const Spacer(),
          Flexible(
            child: Text(
              _isFindBugMode
                  ? 'PENALTY: -$_wrongClicks PTS'
                  : '${data.id} · ${_checked ? 'CHECKED' : 'NOT CHECKED'}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: L1PuzzleTheme.muted,
                fontFamily: 'monospace',
                fontSize: 9,
              ),
            ),
          ),
        ],
      ),
      if (!_isFindBugMode || _bugFound)
        SizedBox(
          height: compact ? 42 : 50,
          child: _primaryButton(
            label: _isFindBugMode ? 'Submit fix' : 'Submit answer',
            onPressed: _checking ? null : _submit,
          ),
        ),
    ],
  );

  Widget _bugContent(bool compact) {
    final potentialReward = math.max(0, data.reward - _wrongClicks);
    if (!_bugFound) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: EdgeInsets.all(compact ? 8 : 12),
            decoration: BoxDecoration(
              color: L1PuzzleTheme.panelHeader,
              border: Border.all(color: L1PuzzleTheme.border),
            ),
            child: Text(
              'Hint: ${data.hint}',
              style: TextStyle(
                color: L1PuzzleTheme.muted,
                fontSize: compact ? 10 : 13,
                height: 1.4,
              ),
            ),
          ),
          const Spacer(),
          Text(
            _bugFeedback ?? 'Click the faulty line in the code editor.',
            style: TextStyle(
              color: _lastWrongLine == null
                  ? L1PuzzleTheme.codeBlue
                  : L1PuzzleTheme.red,
              fontSize: compact ? 10 : 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: compact ? 4 : 8),
          Text(
            'FIX REWARD: $potentialReward XP',
            style: TextStyle(
              color: L1PuzzleTheme.teal,
              fontFamily: 'monospace',
              fontSize: compact ? 9 : 11,
            ),
          ),
        ],
      );
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: EdgeInsets.all(compact ? 7 : 10),
            decoration: BoxDecoration(
              color: L1PuzzleTheme.panelHeader,
              border: Border.all(color: L1PuzzleTheme.teal),
            ),
            child: Text(
              _bugFeedback ?? 'Bug found. Choose the correct fix.',
              style: TextStyle(
                color: L1PuzzleTheme.teal,
                fontSize: compact ? 10 : 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(height: compact ? 5 : 8),
          for (final choice in data.choices) ...[
            _bugFixChoice(choice, compact),
            SizedBox(height: compact ? 5 : 8),
          ],
          Text(
            'FIX REWARD: $potentialReward XP',
            style: TextStyle(
              color: L1PuzzleTheme.teal,
              fontFamily: 'monospace',
              fontSize: compact ? 9 : 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _bugFixChoice(PuzzleChoice choice, bool compact) {
    final selected = _selectedChoice == choice.label;
    final color = _wrongChoice && selected
        ? L1PuzzleTheme.red
        : selected
        ? L1PuzzleTheme.lavender
        : L1PuzzleTheme.border;
    return InkWell(
      key: ValueKey('bug-fix-${choice.label}'),
      onTap: _checking || _completed ? null : () => _selectChoice(choice.label),
      child: Container(
        constraints: BoxConstraints(minHeight: compact ? 42 : 50),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 12,
          vertical: compact ? 6 : 9,
        ),
        decoration: BoxDecoration(
          color: L1PuzzleTheme.chip,
          border: Border.all(color: color, width: selected ? 2 : 1),
        ),
        child: Row(
          children: [
            Text(
              choice.label,
              style: TextStyle(
                color: color,
                fontFamily: 'monospace',
                fontSize: compact ? 10 : 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(width: compact ? 8 : 12),
            Expanded(
              child: Text(
                choice.output,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: L1PuzzleTheme.text,
                  fontFamily: 'monospace',
                  fontSize: compact ? 10 : 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _predictionChoices(bool compact) => LayoutBuilder(
    builder: (context, constraints) {
      final singleColumn = data.choices.any(
        (choice) => choice.output.length > 36,
      );
      final columnCount = singleColumn ? 1 : 2;
      final cardWidth =
          (constraints.maxWidth - 8 * (columnCount - 1)) / columnCount;
      return SingleChildScrollView(
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final choice in data.choices)
              SizedBox(
                width: cardWidth,
                height: singleColumn
                    ? (compact ? 72 : 78)
                    : (compact ? 96 : 116),
                child: _predictionChoiceCard(choice, compact),
              ),
          ],
        ),
      );
    },
  );

  Widget _predictionChoiceCard(PuzzleChoice choice, bool compact) {
    final selected = _selectedChoice == choice.label;
    final color = _wrongChoice && selected
        ? L1PuzzleTheme.red
        : _completed && selected
        ? L1PuzzleTheme.teal
        : selected
        ? L1PuzzleTheme.lavender
        : L1PuzzleTheme.border;
    return InkWell(
      onTap: _checking || _completed ? null : () => _selectChoice(choice.label),
      child: Container(
        padding: EdgeInsets.all(compact ? 6 : 9),
        decoration: BoxDecoration(
          color: L1PuzzleTheme.chip,
          border: Border.all(color: color, width: selected ? 2 : 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              choice.label,
              style: TextStyle(
                color: color,
                fontFamily: 'monospace',
                fontSize: compact ? 10 : 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: compact ? 3 : 6),
            Expanded(
              child: Text(
                choice.output,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: L1PuzzleTheme.text,
                  fontFamily: 'monospace',
                  fontSize: compact ? 8 : 10,
                  height: 1.25,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _answerChip(String chip, bool compact, {String keySuffix = ''}) {
    final used = _answers.contains(chip);
    final chipWidget = InkWell(
      key: ValueKey('answer-chip-$chip$keySuffix'),
      onTap: used ? null : () => _fillFirstEmpty(chip),
      child: Container(
        constraints: BoxConstraints(minHeight: compact ? 34 : 40),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: L1PuzzleTheme.chip,
          border: Border.all(color: L1PuzzleTheme.border),
        ),
        child: Text(
          chip,
          style: TextStyle(
            color: used ? L1PuzzleTheme.muted : L1PuzzleTheme.text,
            fontFamily: 'monospace',
            fontSize: compact ? 10 : 12,
          ),
        ),
      ),
    );
    if (!_isDragMode || used || _completed) return chipWidget;
    return Draggable<String>(
      data: chip,
      feedback: Material(
        color: Colors.transparent,
        child: Opacity(opacity: 0.9, child: chipWidget),
      ),
      childWhenDragging: Opacity(opacity: 0.4, child: chipWidget),
      child: chipWidget,
    );
  }

  Widget _explanations(bool compact) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        'CORRECT ANSWER · WHY IT WORKS',
        style: TextStyle(
          color: L1PuzzleTheme.teal,
          fontFamily: 'monospace',
          fontSize: compact ? 9 : 11,
        ),
      ),
      SizedBox(height: compact ? 8 : 12),
      Expanded(
        child: ListView.separated(
          padding: EdgeInsets.only(bottom: compact ? 6 : 10),
          itemCount: data.explanations.length,
          separatorBuilder: (context, index) =>
              SizedBox(height: compact ? 6 : 10),
          itemBuilder: (context, index) {
            final explanation = data.explanations[index];
            return Container(
              padding: EdgeInsets.all(compact ? 7 : 12),
              decoration: BoxDecoration(
                color: L1PuzzleTheme.editor,
                border: Border.all(color: L1PuzzleTheme.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${explanation.number}   ${explanation.code}',
                    style: TextStyle(
                      color: L1PuzzleTheme.teal,
                      fontFamily: 'monospace',
                      fontSize: compact ? 10 : 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: compact ? 3 : 5),
                  Text(
                    explanation.description,
                    style: TextStyle(
                      color: L1PuzzleTheme.muted,
                      fontSize: compact ? 10 : 12,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
      SizedBox(
        height: compact ? 38 : 50,
        child: _primaryButton(label: 'DONE', onPressed: widget.onDone),
      ),
    ],
  );

  Widget _completionStrip(bool compact) => Container(
    decoration: const BoxDecoration(
      color: L1PuzzleTheme.panelHeader,
      border: Border(top: BorderSide(color: L1PuzzleTheme.border, width: 2)),
    ),
    padding: EdgeInsets.all(compact ? 7 : 13),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '◆  TASK ${data.taskNumber} COMPLETE · '
          '${data.taskNumber}/${data.levelTaskCount}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: L1PuzzleTheme.teal,
            fontFamily: 'monospace',
            fontSize: compact ? 9 : 11,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          data.completedMessage,
          maxLines: compact ? 1 : 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: L1PuzzleTheme.text,
            fontSize: compact ? 11 : 14,
          ),
        ),
      ],
    ),
  );

  Widget _primaryButton({
    required String label,
    required VoidCallback? onPressed,
  }) => ElevatedButton(
    onPressed: onPressed,
    style: ElevatedButton.styleFrom(
      backgroundColor: L1PuzzleTheme.neonBlue,
      foregroundColor: Colors.white,
      disabledBackgroundColor: L1PuzzleTheme.neonBlue.withValues(alpha: 0.5),
      shape: const RoundedRectangleBorder(),
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 14),
    ),
    child: Row(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'monospace',
            fontWeight: FontWeight.bold,
          ),
        ),
        const Spacer(),
        const Text('>'),
      ],
    ),
  );

  TextStyle _pixelTitleStyle(double size) =>
      GoogleFonts.pressStart2p(color: L1PuzzleTheme.text, fontSize: size);
}

class _PuzzlePopup extends StatelessWidget {
  const _PuzzlePopup({
    required this.icon,
    required this.title,
    required this.action,
    required this.onPressed,
    this.detail,
  });

  final String icon;
  final String title;
  final String? detail;
  final String action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: L1PuzzleTheme.popup,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(icon, style: const TextStyle(fontSize: 34, color: Colors.white)),
          const SizedBox(height: 6),
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.pressStart2p(color: Colors.white, fontSize: 12),
          ),
          if (detail != null) ...[
            const SizedBox(height: 8),
            Text(
              detail!,
              style: GoogleFonts.pressStart2p(
                color: Colors.white,
                fontSize: 15,
              ),
            ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: L1PuzzleTheme.neonBlue,
                foregroundColor: Colors.white,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(vertical: 13),
              ),
              child: Text(action),
            ),
          ),
        ],
      ),
    ),
  );
}

class _GridPainter extends CustomPainter {
  const _GridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = L1PuzzleTheme.grid
      ..strokeWidth = 0.8;
    for (var x = 0.0; x < size.width; x += 28) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var y = 0.0; y < size.height; y += 28) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GridPainter oldDelegate) => false;
}
