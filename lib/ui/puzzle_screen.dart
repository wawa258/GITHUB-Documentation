import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/l1_t1_puzzle_data.dart';
import '../data/helper_bot_data.dart';
import '../data/wrong_answer_reasons.dart';
import '../models/puzzle_progress.dart';
import 'helper_bot_panel.dart';
import 'task_ui_style.dart';
import '../services/game_audio.dart';
import '../data/points_rules.dart';

const _taskBackground = 'assets/images/task_ui/task_background.svg';
const _predictBackground = 'assets/images/task_ui/task_background_predict.svg';

const _cKeywords = {
  'void',
  'int',
  'float',
  'double',
  'char',
  'long',
  'short',
  'unsigned',
  'const',
  'static',
  'struct',
  'typedef',
  'for',
  'if',
  'else',
  'while',
  'do',
  'return',
  'switch',
  'case',
  'default',
  'break',
  'continue',
  'sizeof',
};

final _cToken = RegExp(
  r'''(//.*$)|("(?:\\.|[^"\\])*"?)|('(?:\\.|[^'\\])*'?)|(#\w+)|([A-Za-z_]\w*)|(\s+)|(.)''',
);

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
  late List<String?> _answers;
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

  /// Layout scale relative to the 844x390 design frame.
  double _ls = 1;

  /// Font scale; kept in a narrower range than [_ls] so text stays readable.
  double _fs = 1;

  PuzzleData get data => widget.data;
  // Click tasks use the same drag-the-answer play: chips can be dragged
  // onto a blank, or tapped to fill the next empty one.
  bool get _isDragMode =>
      data.mode == PuzzleMode.drag || data.mode == PuzzleMode.click;
  bool get _isFindBugMode => data.mode == PuzzleMode.findBug;
  bool get _isPredictMode => data.mode == PuzzleMode.predictOutput;
  bool get _usesChoices => _isPredictMode || _isFindBugMode;

  String get _modeTitle => switch (data.mode) {
    PuzzleMode.drag => 'Drag the Answer',
    PuzzleMode.click => 'Drag the Answer',
    PuzzleMode.predictOutput => 'Predict the Output',
    PuzzleMode.findBug => 'Find the bug',
  };

  int get _level =>
      int.tryParse(RegExp(r'^L(\d+)').firstMatch(data.id)?.group(1) ?? '') ?? 1;

  @override
  void initState() {
    super.initState();
    _start();
  }

  /// Starts [data] from its saved progress.
  void _start() {
    _answers = List<String?>.filled(data.blanks.length, null);
    _score = widget.progress.score;
    _attempts = widget.progress.attempts;
    _wrongClicks = widget.progress.wrongClicks;
    _completed = widget.progress.completed;
  }

  @override
  void didUpdateWidget(covariant PuzzleScreen<P> oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Another puzzle in the same place: start it fresh (its own blanks,
    // choices and saved tries), not with the previous puzzle's answers.
    if (oldWidget.data.id != widget.data.id) {
      _wrongBlanks = {};
      _lockedBlanks = {};
      _checked = false;
      _checking = false;
      _hintShown = false;
      _selectedChoice = null;
      _wrongChoice = false;
      _bugFound = false;
      _lastWrongLine = null;
      _bugFeedback = null;
      _saveError = null;
      _start();
    }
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
    GameAudio.instance.play(Sfx.drop);
  }

  void _clear(int index) {
    if (_completed ||
        _checking ||
        _wrongBlanks.contains(index) ||
        _lockedBlanks.contains(index)) {
      return;
    }
    if (_answers[index] == null) return;
    GameAudio.instance.play(Sfx.pick);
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
        icon: Icons.info_outline,
        title: 'FINISH THE TASK',
        action: 'Answer',
        onPressed: () => Navigator.pop(context),
      ),
    );
  }

  /// Why the current answer is wrong, for the wrong-answer popup.
  String get _wrongReason => _usesChoices
      ? wrongChoiceReason(data, _selectedChoice)
      : wrongBlanksReason(data, _answers, _wrongBlanks);

  Future<void> _showWrongDialog() async {
    final reason = _wrongReason;
    final retry = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _PuzzlePopup(
        icon: Icons.close,
        accent: TaskUiColors.red,
        title: 'WRONG ANSWER',
        detail: '-${PointsRules.wrongAnswerPenalty} PTS',
        body: reason,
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
    GameAudio.instance.play(Sfx.click);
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
      GameAudio.instance.play(Sfx.correct);
      setState(() {
        _bugFound = true;
        _lastWrongLine = null;
        _bugFeedback = 'BUG FOUND. Choose the correct fix.';
      });
      return;
    }

    final previousWrongClicks = _wrongClicks;
    final nextWrongClicks = previousWrongClicks + 1;
    GameAudio.instance.play(Sfx.wrong);
    setState(() {
      _checking = true;
      _lastWrongLine = lineNumber;
      _wrongClicks = nextWrongClicks;
      _bugFeedback =
          'Wrong line. -${PointsRules.wrongAnswerPenalty} points. '
          '${wrongLineReason(data, lineNumber)}';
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
          icon: Icons.bug_report_outlined,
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
      GameAudio.instance.play(Sfx.taskDone);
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
    // One wrong answer = one more try (-10 points). Wrong line clicks are
    // counted separately, so a wrong fix is not counted twice.
    final nextAttempts = _attempts + 1;
    GameAudio.instance.play(Sfx.wrong);
    setState(() {
      _wrongBlanks = wrong;
      _wrongChoice = _usesChoices;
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
      builder: (context) => _PuzzlePopup(
        icon: Icons.info_outline,
        title: 'HINT',
        body: data.hint,
        action: 'GOT IT',
        onPressed: () => Navigator.pop(context),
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

  // ---------------------------------------------------------------------------
  // Text styles
  // ---------------------------------------------------------------------------

  TextStyle _mono(
    double size,
    Color color, {
    FontWeight weight = FontWeight.w400,
    double? height,
    double? spacing,
  }) => taskMono(size, color, weight: weight, height: height, spacing: spacing);

  TextStyle _body(double size, Color color, {double height = 1.45}) =>
      taskBody(size, color, height: height);

  TextStyle _pixel(double size, Color color) => taskPixel(size, color);

  double _font(double designSize, {double min = 8}) =>
      math.max(min, designSize * _fs);

  // ---------------------------------------------------------------------------
  // Layout
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: true,
      focusNode: _focusNode,
      onKeyEvent: _onKey,
      child: Material(
        color: TaskUiColors.background,
        child: Stack(
          children: [
            Positioned.fill(
              child: SvgPicture.asset(
                _isPredictMode ? _predictBackground : _taskBackground,
                fit: BoxFit.fill,
              ),
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final scale = math.min(
                    constraints.maxWidth / 844,
                    constraints.maxHeight / 390,
                  );
                  _ls = scale.clamp(0.7, 1.8).toDouble();
                  _fs = scale.clamp(0.85, 1.6).toDouble();
                  final stacked = constraints.maxWidth < 560;
                  final side = 26 * _ls;
                  return Padding(
                    padding: EdgeInsets.fromLTRB(0, 14 * _ls, 0, 8 * _ls),
                    child: Column(
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: side),
                          child: _header(),
                        ),
                        SizedBox(height: 18 * _ls),
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: side),
                            child: stacked
                                ? _stackedBody(constraints)
                                : _wideBody(),
                          ),
                        ),
                        if (_saveError != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              _saveError!,
                              style: _body(
                                _font(11),
                                TaskUiColors.red,
                                height: 1.2,
                              ),
                            ),
                          ),
                        SizedBox(height: 12 * _ls),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10 * _ls),
                          child: _footer(),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _wideBody() => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(flex: _completed ? 54 : 467, child: _editor()),
      SizedBox(width: 17 * _ls),
      Expanded(
        flex: _completed ? 46 : 308,
        child: _completed ? _explanations() : _puzzlePanel(),
      ),
    ],
  );

  Widget _stackedBody(BoxConstraints constraints) {
    final panelHeight = math
        .min(420.0, constraints.maxHeight * 0.54)
        .clamp(280.0, 420.0);
    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: panelHeight,
            child: _editor(),
          ),
          SizedBox(height: 14 * _ls),
          SizedBox(
            width: double.infinity,
            height: panelHeight,
            child: _completed ? _explanations() : _puzzlePanel(),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Header & footer
  // ---------------------------------------------------------------------------

  Widget _header() {
    final buttonSize = math.max(28.0, 35 * _ls);
    return Row(
      children: [
        Tooltip(
          message: 'Return to room',
          child: Material(
            color: TaskUiColors.box,
            child: InkWell(
              key: const ValueKey('puzzle-back-button'),
              onTap: widget.onDone,
              child: Container(
                width: buttonSize,
                height: buttonSize,
                decoration: BoxDecoration(
                  border: Border.all(color: TaskUiColors.border),
                ),
                child: Icon(
                  Icons.arrow_back,
                  color: TaskUiColors.text,
                  size: buttonSize * 0.46,
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: 14 * _ls),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                data.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _mono(_font(8.5), TaskUiColors.lavender, spacing: 0.6),
              ),
              SizedBox(height: 5 * _ls),
              Text(
                _modeTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _pixel(_font(14, min: 10), TaskUiColors.text),
              ),
            ],
          ),
        ),
        if (_completed) ...[_rewardBadge(), SizedBox(width: 12 * _ls)],
        if (!_completed) ...[_helperBotButton(), SizedBox(width: 12 * _ls)],
        Text('CODENECT', style: _pixel(_font(10), TaskUiColors.lavender)),
      ],
    );
  }

  /// Opens the Helper Bot, which explains this task's answer options.
  Widget _helperBotButton() {
    final size = math.max(28.0, 35 * _ls);
    return Tooltip(
      message: 'Helper Bot: explains the answer options',
      child: Material(
        color: TaskUiColors.box,
        child: InkWell(
          key: const ValueKey('puzzle-helper-bot'),
          onTap: () => showHelperBot(
            context,
            sections: helperSectionsFor(data, bugFound: _bugFound),
          ),
          child: Container(
            height: size,
            padding: EdgeInsets.symmetric(horizontal: 8 * _ls),
            decoration: BoxDecoration(
              border: Border.all(color: TaskUiColors.yellowBorder),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox.square(
                  dimension: size * 0.58,
                  child: const CustomPaint(painter: HelperBotFacePainter()),
                ),
                SizedBox(width: 7 * _ls),
                Text(
                  'HELPER',
                  style: _mono(
                    _font(9.5, min: 8),
                    TaskUiColors.yellow,
                    weight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _rewardBadge() {
    const reward = PointsRules.expPerTask;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10 * _ls, vertical: 5 * _ls),
      decoration: BoxDecoration(
        color: TaskUiColors.box,
        border: Border.all(color: TaskUiColors.chipBorder),
      ),
      child: TweenAnimationBuilder<int>(
        tween: IntTween(begin: 0, end: reward),
        duration: const Duration(milliseconds: 700),
        builder: (context, amount, child) => Text(
          '+ $amount XP',
          style: _mono(_font(10), TaskUiColors.yellow, weight: FontWeight.w700),
        ),
      ),
    );
  }

  Widget _footer() => Container(
    height: math.max(18.0, 23 * _ls),
    padding: EdgeInsets.symmetric(horizontal: 16 * _ls),
    decoration: BoxDecoration(
      color: TaskUiColors.box.withValues(alpha: 0.85),
      border: Border.all(color: TaskUiColors.footerBorder),
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(
            'CODE. CONNECT. MAKE A DIFFERENCE.',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _mono(_font(7.5, min: 7), TaskUiColors.lavender),
          ),
        ),
        SizedBox(width: 12 * _ls),
        Text(
          '${_modeTitle.toUpperCase()} · LEVEL $_level',
          maxLines: 1,
          style: _mono(_font(7.5, min: 7), TaskUiColors.lavender),
        ),
      ],
    ),
  );

  // ---------------------------------------------------------------------------
  // Code editor
  // ---------------------------------------------------------------------------

  Widget _editor() {
    return Container(
      decoration: BoxDecoration(
        color: TaskUiColors.editor,
        border: Border.all(color: TaskUiColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _editorTab(),
          Expanded(child: _codeArea()),
          if (_completed) _completionStrip(),
          _editorStatusBar(),
        ],
      ),
    );
  }

  Widget _editorTab() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Container(
        height: math.max(26.0, 35 * _ls),
        color: TaskUiColors.editorHeader,
        padding: EdgeInsets.symmetric(horizontal: 13 * _ls),
        child: Row(
          children: [
            Text(
              '{ }',
              style: _mono(
                _font(10.5),
                TaskUiColors.yellow,
                weight: FontWeight.w700,
              ),
            ),
            SizedBox(width: 10 * _ls),
            Flexible(
              child: Text(
                data.fileName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _mono(_font(10.5), TaskUiColors.text),
              ),
            ),
            const Spacer(),
            Text(
              'C / PUZZLE EDITOR',
              style: _mono(_font(7.5, min: 7), TaskUiColors.lavender),
            ),
          ],
        ),
      ),
      SizedBox(
        height: 2,
        child: Align(
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: 0.44,
            child: Container(color: TaskUiColors.yellow),
          ),
        ),
      ),
    ],
  );

  Widget _editorStatusBar() {
    final String left;
    final String right;
    if (_usesChoices) {
      final function = _functionName();
      left = function == null ? 'C SOURCE' : 'FUNCTION / $function()';
      right = 'READ ONLY';
    } else {
      left = data.fileName.endsWith('.h') ? 'C HEADER' : 'C SOURCE';
      right = 'UTF-8  ·  ${data.lineCount} LINES';
    }
    return Container(
      height: math.max(20.0, 25 * _ls),
      color: TaskUiColors.editorHeader.withValues(alpha: 0.7),
      padding: EdgeInsets.symmetric(horizontal: 13 * _ls),
      child: Row(
        children: [
          Expanded(
            child: Text(
              left,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _mono(_font(7.5, min: 7), TaskUiColors.lavender),
            ),
          ),
          SizedBox(width: 12 * _ls),
          Text(right, style: _mono(_font(7.5, min: 7), TaskUiColors.lavender)),
        ],
      ),
    );
  }

  String? _functionName() {
    final pattern = RegExp(r'([A-Za-z_]\w*)\s*\([^;]*\)\s*\{');
    final keys = data.fixedLines.keys.toList()..sort();
    for (final key in keys) {
      for (final match in pattern.allMatches(data.fixedLines[key]!)) {
        final name = match.group(1)!;
        if (!_cKeywords.contains(name)) return name;
      }
    }
    return null;
  }

  Widget _codeArea() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final longestLine = <int>[
          ...data.fixedLines.values.map((line) => line.length),
          ...data.blanks.map(
            (blank) => blank.before.length + 14 + blank.after.length,
          ),
        ].reduce(math.max);
        final verticalPadding = 12 * _ls;
        final availableHeight = math.max(
          40.0,
          constraints.maxHeight - verticalPadding * 2,
        );
        final maximumSize = (_usesChoices ? 12.5 : 15.0) * _fs;
        final digits = '${data.lineCount}'.length;
        final fontSize = math
            .min(
              maximumSize,
              math.min(
                (constraints.maxWidth - 48 - digits * 8) / (longestLine * 0.62),
                availableHeight / (data.lineCount * 1.5),
              ),
            )
            .clamp(9.0, maximumSize)
            .toDouble();
        final lineHeight = (availableHeight / data.lineCount)
            .clamp(fontSize * 1.5, fontSize * 3.2)
            .toDouble();
        final gutterWidth = digits * fontSize * 0.7 + 18 * _ls;

        Widget lines = Column(
          crossAxisAlignment: _isFindBugMode
              ? CrossAxisAlignment.stretch
              : CrossAxisAlignment.start,
          children: [
            for (var line = 1; line <= data.lineCount; line++)
              _codeLine(line, fontSize, lineHeight, gutterWidth),
          ],
        );
        if (_isFindBugMode) {
          lines = ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: IntrinsicWidth(child: lines),
          );
        }
        return Padding(
          padding: EdgeInsets.symmetric(vertical: verticalPadding),
          child: SingleChildScrollView(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: lines,
            ),
          ),
        );
      },
    );
  }

  Widget _codeLine(
    int lineNumber,
    double fontSize,
    double lineHeight,
    double gutterWidth,
  ) {
    final blankIndex = data.blanks.indexWhere(
      (blank) => blank.line == lineNumber,
    );
    final fixedLine = data.fixedLines[lineNumber];
    final isCorrectLine =
        _isFindBugMode && _bugFound && lineNumber == data.bugLine;
    final isWrongLine = _isFindBugMode && lineNumber == _lastWrongLine;

    final Widget code;
    if (fixedLine != null) {
      code = _usesChoices
          ? Text.rich(
              TextSpan(children: _highlight(fixedLine)),
              maxLines: 1,
              softWrap: false,
              style: _mono(fontSize, TaskUiColors.text),
            )
          : Text(
              fixedLine,
              maxLines: 1,
              softWrap: false,
              style: _mono(fontSize, TaskUiColors.text),
            );
    } else if (blankIndex >= 0) {
      code = _blankCode(blankIndex, fontSize);
    } else {
      code = const SizedBox.shrink();
    }

    final row = SizedBox(
      height: lineHeight,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: gutterWidth,
            child: Padding(
              padding: EdgeInsets.only(right: 10 * _ls),
              child: Text(
                '$lineNumber',
                textAlign: TextAlign.right,
                style: _mono(
                  fontSize * 0.92,
                  isCorrectLine
                      ? TaskUiColors.green
                      : isWrongLine
                      ? TaskUiColors.red
                      : TaskUiColors.lavender,
                ),
              ),
            ),
          ),
          Container(width: 1, color: TaskUiColors.border),
          SizedBox(width: 12 * _ls),
          code,
          SizedBox(width: 16 * _ls),
        ],
      ),
    );
    if (!_isFindBugMode) return row;

    return InkWell(
      key: ValueKey('bug-line-$lineNumber'),
      hoverColor: TaskUiColors.lavender.withValues(alpha: 0.07),
      onTap: _checking || _completed || _bugFound
          ? null
          : () => _selectBugLine(lineNumber),
      child: Container(
        decoration: BoxDecoration(
          color: isCorrectLine
              ? TaskUiColors.green.withValues(alpha: 0.12)
              : isWrongLine
              ? TaskUiColors.red.withValues(alpha: 0.12)
              : Colors.transparent,
          border: Border(
            left: BorderSide(
              color: isCorrectLine
                  ? TaskUiColors.green
                  : isWrongLine
                  ? TaskUiColors.red
                  : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: row,
      ),
    );
  }

  List<TextSpan> _highlight(String line) {
    final spans = <TextSpan>[];
    for (final match in _cToken.allMatches(line)) {
      final token = match.group(0)!;
      final Color color;
      if (match.group(1) != null) {
        color = TaskUiColors.lavender;
      } else if (match.group(2) != null || match.group(3) != null) {
        color = TaskUiColors.string;
      } else if (match.group(4) != null ||
          (match.group(5) != null && _cKeywords.contains(token))) {
        color = TaskUiColors.blue;
      } else {
        color = TaskUiColors.text;
      }
      spans.add(
        TextSpan(
          text: token,
          style: TextStyle(color: color),
        ),
      );
    }
    return spans;
  }

  Widget _blankCode(int index, double fontSize) {
    final blank = data.blanks[index];
    return RichText(
      maxLines: 1,
      softWrap: false,
      text: TextSpan(
        style: _mono(fontSize, TaskUiColors.blue),
        children: [
          TextSpan(text: blank.before),
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: _answerBlankTarget(index, fontSize),
          ),
          TextSpan(text: blank.after),
        ],
      ),
    );
  }

  Widget _answerBlankTarget(int index, double fontSize) {
    final value = _answers[index];
    final wrong = _wrongBlanks.contains(index);
    final correct = _lockedBlanks.contains(index) || _completed;
    final stateColor = wrong
        ? TaskUiColors.red
        : correct
        ? TaskUiColors.green
        : null;
    return DragTarget<String>(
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
      builder: (context, candidates, rejected) {
        final hovering = candidates.isNotEmpty;
        final empty = value == null;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: empty ? null : () => _clear(index),
          child: Container(
            key: ValueKey('answer-blank-$index'),
            constraints: BoxConstraints(minWidth: fontSize * 5),
            margin: const EdgeInsets.symmetric(horizontal: 2),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
            decoration: BoxDecoration(
              color: hovering
                  ? TaskUiColors.yellow.withValues(alpha: 0.12)
                  : empty
                  ? TaskUiColors.editorHeader
                  : stateColor?.withValues(alpha: 0.1),
              border: stateColor != null
                  ? Border.all(color: stateColor, width: 1.2)
                  : empty || hovering
                  ? Border.all(
                      color: hovering
                          ? TaskUiColors.yellow
                          : TaskUiColors.chipBorder,
                    )
                  : const Border(
                      bottom: BorderSide(color: TaskUiColors.yellow),
                    ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (empty) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    color: TaskUiColors.yellow,
                    child: Text(
                      '${data.blanks[index].number}',
                      style: _mono(
                        fontSize * 0.62,
                        TaskUiColors.onYellow,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
                Text(
                  value ?? '__________',
                  style: _mono(
                    fontSize,
                    empty
                        ? TaskUiColors.chipBorder
                        : wrong
                        ? TaskUiColors.red
                        : TaskUiColors.blue,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _completionStrip() => Container(
    decoration: const BoxDecoration(
      color: TaskUiColors.editorHeader,
      border: Border(top: BorderSide(color: TaskUiColors.green)),
    ),
    padding: EdgeInsets.symmetric(horizontal: 13 * _ls, vertical: 8 * _ls),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '◆  TASK ${data.taskNumber} COMPLETE · '
          '${data.taskNumber}/${data.levelTaskCount}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: _mono(_font(9), TaskUiColors.green, weight: FontWeight.w700),
        ),
        SizedBox(height: 4 * _ls),
        Text(
          data.completedMessage,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: _body(_font(10.5), TaskUiColors.text, height: 1.3),
        ),
      ],
    ),
  );

  // ---------------------------------------------------------------------------
  // Right panel
  // ---------------------------------------------------------------------------

  Widget _puzzlePanel() {
    final heading = _isPredictMode ? 'CHOOSE THE OUTPUT' : 'ANSWER BANK';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: 4 * _ls),
        Row(
          children: [
            Expanded(
              child: Text(
                heading,
                style: _mono(
                  _font(10.5),
                  TaskUiColors.yellow,
                  weight: FontWeight.w700,
                  spacing: 0.8,
                ),
              ),
            ),
            if (_isPredictMode) _hintButton(iconOnly: true),
          ],
        ),
        SizedBox(height: 10 * _ls),
        Text(data.instruction, style: _body(_font(11), TaskUiColors.text)),
        SizedBox(height: 12 * _ls),
        Expanded(
          child: switch (data.mode) {
            PuzzleMode.predictOutput => _predictionChoices(),
            PuzzleMode.findBug => _bugContent(),
            _ => _answerBank(),
          },
        ),
        SizedBox(height: 8 * _ls),
        if (!_usesChoices) ...[
          Row(
            children: [
              _hintButton(),
              SizedBox(width: 10 * _ls),
              Expanded(
                child: Text(
                  '${data.id}  ·  ${_checked ? 'CHECKED' : 'NOT CHECKED'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: _mono(_font(7.5, min: 7), TaskUiColors.lavender),
                ),
              ),
            ],
          ),
          SizedBox(height: 8 * _ls),
        ],
        if (_isFindBugMode) ...[_bugStatusRow(), SizedBox(height: 8 * _ls)],
        if (!_isFindBugMode || _bugFound)
          SizedBox(
            height: math.max(34.0, 36 * _ls),
            child: _primaryButton(
              label: _isFindBugMode
                  ? 'Submit fix'
                  : _isPredictMode
                  ? 'Submit answer'
                  : 'Check answer',
              onPressed: _checking ? null : _submit,
            ),
          ),
      ],
    );
  }

  Widget _hintButton({bool iconOnly = false}) {
    final icon = Icon(
      Icons.info_outline,
      size: _font(13, min: 12),
      color: TaskUiColors.text,
    );
    return Tooltip(
      message: 'Show hint',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: const ValueKey('puzzle-hint-button'),
          onTap: _checking || _completed ? null : _showHint,
          child: Container(
            constraints: const BoxConstraints(minHeight: 28, minWidth: 28),
            padding: EdgeInsets.symmetric(
              horizontal: iconOnly ? 6 : 10 * _ls,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              border: Border.all(color: TaskUiColors.border),
            ),
            child: iconOnly
                ? icon
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      icon,
                      SizedBox(width: 8 * _ls),
                      Text(
                        'Hint',
                        style: _mono(_font(10), TaskUiColors.lavender),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _answerBank() => SingleChildScrollView(
    child: Wrap(
      spacing: 8 * _ls,
      runSpacing: 8 * _ls,
      children: [
        for (var index = 0; index < _pool.length; index++)
          _answerChip(
            _pool[index],
            keySuffix:
                _pool.indexOf(_pool[index]) == _pool.lastIndexOf(_pool[index])
                ? ''
                : '-$index',
          ),
      ],
    ),
  );

  Widget _answerChip(String chip, {String keySuffix = ''}) {
    final used = _answers.contains(chip);
    final chipWidget = Material(
      color: TaskUiColors.box.withValues(alpha: 0.6),
      child: InkWell(
        key: ValueKey('answer-chip-$chip$keySuffix'),
        onTap: used ? null : () => _fillFirstEmpty(chip),
        child: Container(
          constraints: BoxConstraints(minHeight: math.max(28.0, 27 * _ls)),
          padding: EdgeInsets.symmetric(horizontal: 10 * _ls, vertical: 5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(1.5),
            border: Border.all(
              color: used ? TaskUiColors.border : TaskUiColors.chipBorder,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _GripDots(
                size: _font(9, min: 8),
                color: used ? TaskUiColors.chipBorder : TaskUiColors.lavender,
              ),
              SizedBox(width: 10 * _ls),
              Text(
                chip,
                style: _mono(
                  _font(10.5),
                  used ? TaskUiColors.chipBorder : TaskUiColors.text,
                ),
              ),
            ],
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

  Widget _labelBox(String label, Color color) => Container(
    width: math.max(18.0, 18 * _ls),
    height: math.max(17.0, 17 * _ls),
    alignment: Alignment.center,
    color: TaskUiColors.editorHeader,
    child: Text(label, style: _mono(_font(10), color, weight: FontWeight.w700)),
  );

  Color _choiceColor(String label) {
    final selected = _selectedChoice == label;
    if (!selected) return TaskUiColors.chipBorder;
    if (_wrongChoice) return TaskUiColors.red;
    if (_completed) return TaskUiColors.green;
    return TaskUiColors.yellow;
  }

  Widget _predictionChoices() => LayoutBuilder(
    builder: (context, constraints) {
      final singleColumn = data.choices.any(
        (choice) => choice.output.split('\n').any((line) => line.length > 30),
      );
      final gap = 8 * _ls;
      final textSize = _font(9.5);
      if (singleColumn) {
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final choice in data.choices) ...[
                _predictionChoiceCard(choice, textSize, singleColumn: true),
                SizedBox(height: gap),
              ],
            ],
          ),
        );
      }
      const columns = 2;
      final rows = (data.choices.length / columns).ceil();
      final outputLines = data.choices
          .map((choice) => '\n'.allMatches(choice.output).length + 1)
          .fold<int>(1, math.max)
          .clamp(1, 4);
      final neededHeight =
          14 * _ls +
          math.max(17.0, 17 * _ls) +
          4 * _ls +
          outputLines * textSize * 1.35;
      final fillHeight = (constraints.maxHeight - gap * (rows - 1)) / rows;
      final cardHeight = math.max(
        neededHeight,
        math.min(fillHeight, 120 * _ls),
      );
      final cardWidth = (constraints.maxWidth - gap * (columns - 1)) / columns;
      return SingleChildScrollView(
        child: Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final choice in data.choices)
              SizedBox(
                width: cardWidth,
                height: cardHeight,
                child: _predictionChoiceCard(choice, textSize),
              ),
          ],
        ),
      );
    },
  );

  Widget _predictionChoiceCard(
    PuzzleChoice choice,
    double textSize, {
    bool singleColumn = false,
  }) {
    final selected = _selectedChoice == choice.label;
    final color = _choiceColor(choice.label);
    final radio = Container(
      width: 10 * _fs + 1,
      height: 10 * _fs + 1,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: selected ? color : TaskUiColors.lavender),
      ),
      child: selected
          ? DecoratedBox(
              decoration: BoxDecoration(shape: BoxShape.circle, color: color),
            )
          : null,
    );
    final output = Text(
      choice.output,
      maxLines: singleColumn ? 3 : 4,
      overflow: TextOverflow.ellipsis,
      style: _mono(textSize, TaskUiColors.text, height: 1.35),
    );
    return Material(
      color: TaskUiColors.editor,
      child: InkWell(
        key: ValueKey('predict-choice-${choice.label}'),
        onTap: _checking || _completed
            ? null
            : () => _selectChoice(choice.label),
        child: Container(
          padding: EdgeInsets.all(7 * _ls),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(1.5),
            border: Border.all(color: color, width: selected ? 1.5 : 1),
          ),
          child: singleColumn
              ? Row(
                  children: [
                    _labelBox(choice.label, TaskUiColors.lavender),
                    SizedBox(width: 10 * _ls),
                    Expanded(child: output),
                    SizedBox(width: 8 * _ls),
                    radio,
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _labelBox(choice.label, TaskUiColors.lavender),
                        const Spacer(),
                        radio,
                      ],
                    ),
                    SizedBox(height: 4 * _ls),
                    Expanded(child: output),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _bugHintBox() => Container(
    padding: EdgeInsets.symmetric(horizontal: 10 * _ls, vertical: 7 * _ls),
    decoration: BoxDecoration(
      color: TaskUiColors.box,
      border: Border.all(color: TaskUiColors.border),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(
            Icons.info_outline,
            size: _font(12, min: 11),
            color: TaskUiColors.text,
          ),
        ),
        SizedBox(width: 9 * _ls),
        Expanded(
          child: Text(
            'Hint: ${data.hint}',
            style: _body(_font(10), TaskUiColors.lavender, height: 1.35),
          ),
        ),
      ],
    ),
  );

  Widget _bugContent() {
    if (!_bugFound) {
      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _bugHintBox(),
            SizedBox(height: 8 * _ls),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: 12 * _ls,
                vertical: 10 * _ls,
              ),
              decoration: BoxDecoration(
                color: TaskUiColors.editor.withValues(alpha: 0.7),
                border: Border.all(color: TaskUiColors.chipBorder),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.ads_click,
                    size: _font(14, min: 12),
                    color: TaskUiColors.yellow,
                  ),
                  SizedBox(width: 10 * _ls),
                  Expanded(
                    child: Text(
                      'Click the faulty line in the code editor to reveal '
                      'the fixes.',
                      style: _body(_font(10), TaskUiColors.text, height: 1.35),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _bugHintBox(),
          for (final choice in data.choices) ...[
            SizedBox(height: 8 * _ls),
            _bugFixChoice(choice),
          ],
        ],
      ),
    );
  }

  Widget _bugStatusRow() {
    final feedback = _bugFeedback;
    return Row(
      children: [
        Expanded(
          child: feedback == null
              ? const SizedBox.shrink()
              : Text(
                  feedback,
                  // Room for the reason a picked line isn't the bug.
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: _mono(
                    _font(8.5, min: 7.5),
                    _bugFound ? TaskUiColors.green : TaskUiColors.red,
                    weight: FontWeight.w700,
                  ),
                ),
        ),
        SizedBox(width: 8 * _ls),
        Text(
          'WRONG LINE: -${PointsRules.wrongAnswerPenalty} PTS',
          style: _mono(_font(8, min: 7.5), TaskUiColors.lavender),
        ),
      ],
    );
  }

  Widget _bugFixChoice(PuzzleChoice choice) {
    final selected = _selectedChoice == choice.label;
    final color = _choiceColor(choice.label);
    return Material(
      color: selected
          ? color.withValues(alpha: 0.08)
          : TaskUiColors.box.withValues(alpha: 0.6),
      child: InkWell(
        key: ValueKey('bug-fix-${choice.label}'),
        onTap: _checking || _completed
            ? null
            : () => _selectChoice(choice.label),
        child: Container(
          constraints: BoxConstraints(minHeight: math.max(30.0, 29 * _ls)),
          padding: EdgeInsets.symmetric(horizontal: 9 * _ls, vertical: 5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(1.5),
            border: Border.all(color: color, width: selected ? 1.5 : 1),
          ),
          child: Row(
            children: [
              _labelBox(choice.label, selected ? color : TaskUiColors.lavender),
              SizedBox(width: 14 * _ls),
              Expanded(
                child: Text(
                  choice.output,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: _mono(_font(10.5), TaskUiColors.text),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _explanations() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SizedBox(height: 4 * _ls),
      Text(
        'CORRECT ANSWER · WHY IT WORKS',
        style: _mono(
          _font(10),
          TaskUiColors.green,
          weight: FontWeight.w700,
          spacing: 0.6,
        ),
      ),
      SizedBox(height: 10 * _ls),
      Expanded(
        child: ListView.separated(
          padding: EdgeInsets.only(bottom: 8 * _ls),
          itemCount: data.explanations.length,
          separatorBuilder: (context, index) => SizedBox(height: 8 * _ls),
          itemBuilder: (context, index) {
            final explanation = data.explanations[index];
            return Container(
              padding: EdgeInsets.all(10 * _ls),
              decoration: const BoxDecoration(
                color: TaskUiColors.editor,
                border: Border(
                  left: BorderSide(color: TaskUiColors.green, width: 2),
                  top: BorderSide(color: TaskUiColors.border),
                  right: BorderSide(color: TaskUiColors.border),
                  bottom: BorderSide(color: TaskUiColors.border),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${explanation.number}   ${explanation.code}',
                    style: _mono(
                      _font(10.5),
                      TaskUiColors.green,
                      weight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 4 * _ls),
                  Text(
                    explanation.description,
                    style: _body(
                      _font(10),
                      TaskUiColors.lavender,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
      SizedBox(
        height: math.max(34.0, 36 * _ls),
        child: _primaryButton(label: 'DONE', onPressed: widget.onDone),
      ),
    ],
  );

  Widget _primaryButton({
    required String label,
    required VoidCallback? onPressed,
  }) => ElevatedButton(
    onPressed: onPressed,
    style: ElevatedButton.styleFrom(
      backgroundColor: TaskUiColors.yellow,
      foregroundColor: TaskUiColors.onYellow,
      disabledBackgroundColor: TaskUiColors.yellow.withValues(alpha: 0.5),
      disabledForegroundColor: TaskUiColors.onYellow.withValues(alpha: 0.6),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
      padding: EdgeInsets.symmetric(horizontal: 16 * _ls),
    ),
    child: Row(
      children: [
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _mono(
              _font(12),
              TaskUiColors.onYellow,
              weight: FontWeight.w700,
            ),
          ),
        ),
        const Spacer(),
        Icon(Icons.arrow_forward, size: _font(15, min: 14)),
      ],
    ),
  );
}

/// Six-dot drag handle drawn in front of each answer chip.
class _GripDots extends StatelessWidget {
  const _GripDots({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final dot = size / 4.5;
    Widget column() => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++) ...[
          if (i > 0) SizedBox(height: dot * 0.75),
          SizedBox(
            width: dot,
            height: dot,
            child: ColoredBox(color: color),
          ),
        ],
      ],
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        column(),
        SizedBox(width: dot * 0.9),
        column(),
      ],
    );
  }
}

class _PuzzlePopup extends StatelessWidget {
  const _PuzzlePopup({
    required this.icon,
    required this.title,
    required this.action,
    required this.onPressed,
    this.detail,
    this.body,
    this.accent = TaskUiColors.yellow,
  });

  final IconData icon;
  final String title;
  final String? detail;
  final String? body;
  final String action;
  final VoidCallback onPressed;
  final Color accent;

  TextStyle _mono(double size, Color color, {FontWeight? weight}) =>
      taskMono(size, color, weight: weight ?? FontWeight.w400);

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: TaskUiColors.box,
    shape: const RoundedRectangleBorder(
      side: BorderSide(color: TaskUiColors.chipBorder),
      borderRadius: BorderRadius.all(Radius.circular(2)),
    ),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: TaskUiColors.editorHeader,
                    border: Border.all(color: TaskUiColors.border),
                  ),
                  child: Icon(icon, size: 16, color: accent),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.pressStart2p(
                      color: TaskUiColors.text,
                      fontSize: 11,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
            if (detail != null) ...[
              const SizedBox(height: 14),
              Text(detail!, style: _mono(15, accent, weight: FontWeight.w700)),
            ],
            if (body != null) ...[
              const SizedBox(height: 14),
              Text(
                body!,
                style: GoogleFonts.inter(
                  color: TaskUiColors.lavender,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
            ],
            const SizedBox(height: 18),
            SizedBox(
              height: 40,
              child: ElevatedButton(
                onPressed: onPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: TaskUiColors.yellow,
                  foregroundColor: TaskUiColors.onYellow,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                child: Text(
                  action,
                  style: _mono(
                    13,
                    TaskUiColors.onYellow,
                    weight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
