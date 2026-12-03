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
  int _score = 0;
  int _attempts = 0;
  String? _saveError;

  PuzzleData get data => widget.data;
  bool get _isDragMode => data.mode == PuzzleMode.drag;

  @override
  void initState() {
    super.initState();
    _answers = List<String?>.filled(data.blanks.length, null);
    _score = widget.progress.score;
    _attempts = widget.progress.attempts;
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
  }) async {
    final next = widget.progress.copyWith(
      completed: completed,
      score: score,
      attempts: attempts,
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
      _checking = false;
    });
  }

  Future<void> _submit() async {
    if (_checking || _completed) return;
    if (_answers.any((answer) => answer == null)) {
      await _showIncompleteDialog();
      return;
    }

    setState(() {
      _checking = true;
      _checked = true;
      _saveError = null;
    });

    if (data.isCorrect(_answers)) {
      try {
        await _saveProgress(
          score: _score + data.reward,
          attempts: _attempts + 1,
          completed: true,
        );
      } catch (_) {
        if (mounted) {
          setState(() {
            _checking = false;
            _checked = false;
            _wrongBlanks = {};
            _lockedBlanks = {};
          });
        }
        return;
      }
      return;
    }

    final wrong = <int>{
      for (var index = 0; index < data.answers.length; index++)
        if (_answers[index] != data.answers[index]) index,
    };
    final nextScore = math.max(0, _score - data.wrongAnswerPenalty).toInt();
    final nextAttempts = _attempts + 1;
    setState(() {
      _wrongBlanks = wrong;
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
      );
    } catch (_) {
      if (mounted) {
        setState(() {
          _checking = false;
          _checked = false;
          _wrongBlanks = {};
          _lockedBlanks = {};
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
                final compact = constraints.maxHeight < 420;
                final padding = compact ? 12.0 : 18.0;
                return Padding(
                  padding: EdgeInsets.all(padding),
                  child: Column(
                    children: [
                      _header(compact),
                      SizedBox(height: compact ? 8 : 14),
                      Expanded(
                        child: Row(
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
          const SizedBox(width: 16),
          if (_completed)
            _rewardBadge()
          else if (_isDragMode)
            _badge('DRAG THE ANSWER'),
          const Spacer(),
          Text(
            data.title,
            style: const TextStyle(color: L1PuzzleTheme.muted, fontSize: 10),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'Puzzle settings',
            onPressed: _showSettings,
            icon: const Icon(Icons.settings, color: L1PuzzleTheme.lavender),
            style: IconButton.styleFrom(
              side: const BorderSide(color: L1PuzzleTheme.lavender),
              shape: const RoundedRectangleBorder(),
            ),
          ),
          IconButton(
            tooltip: 'Return to room',
            onPressed: widget.onDone,
            icon: const Icon(Icons.close, color: L1PuzzleTheme.lavender),
            style: IconButton.styleFrom(
              side: const BorderSide(color: L1PuzzleTheme.lavender),
              shape: const RoundedRectangleBorder(),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _rewardBadge() => Container(
    constraints: const BoxConstraints(minWidth: 140),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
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
    final textSize = compact ? 13.0 : 16.0;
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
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
                ],
              ),
            ),
          ),
          if (_completed) _completionStrip(compact),
        ],
      ),
    );
  }

  Widget _codeLine(int lineNumber, double fontSize) {
    final blankIndex = data.blanks.indexWhere(
      (blank) => blank.line == lineNumber,
    );
    final fixedLine = data.fixedLines[lineNumber];
    final color = lineNumber == 2 ? L1PuzzleTheme.text : L1PuzzleTheme.codeBlue;
    return Row(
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
        Expanded(
          child: fixedLine != null
              ? Text(
                  fixedLine,
                  maxLines: 1,
                  softWrap: false,
                  style: TextStyle(
                    color: color,
                    fontFamily: 'monospace',
                    fontSize: fontSize,
                  ),
                )
              : _blankCode(blankIndex, fontSize),
        ),
      ],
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
        onTap: value == null ? null : () => _clear(index),
        child: Container(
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
      Text(
        _isDragMode ? 'Drag the Answer' : 'Click the Answer',
        style: _pixelTitleStyle(compact ? 9 : 12),
      ),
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
        child: SingleChildScrollView(
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final chip in _pool) _answerChip(chip, compact)],
          ),
        ),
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
          Text(
            '${data.id} · ${_checked ? 'CHECKED' : 'NOT CHECKED'}',
            style: const TextStyle(
              color: L1PuzzleTheme.muted,
              fontFamily: 'monospace',
              fontSize: 9,
            ),
          ),
        ],
      ),
      SizedBox(
        height: compact ? 42 : 50,
        child: _primaryButton(
          label: 'Submit answer',
          onPressed: _checking ? null : _submit,
        ),
      ),
    ],
  );

  Widget _answerChip(String chip, bool compact) {
    final used = _answers.contains(chip);
    final chipWidget = InkWell(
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
      for (final explanation in data.explanations) ...[
        Container(
          padding: EdgeInsets.all(compact ? 9 : 12),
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
              const SizedBox(height: 5),
              Text(
                explanation.description,
                style: TextStyle(
                  color: L1PuzzleTheme.muted,
                  fontSize: compact ? 10 : 12,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: compact ? 7 : 10),
      ],
      const Spacer(),
      SizedBox(
        height: compact ? 42 : 50,
        child: _primaryButton(label: 'DONE', onPressed: widget.onDone),
      ),
    ],
  );

  Widget _completionStrip(bool compact) => Container(
    decoration: const BoxDecoration(
      color: L1PuzzleTheme.panelHeader,
      border: Border(top: BorderSide(color: L1PuzzleTheme.border, width: 2)),
    ),
    padding: EdgeInsets.all(compact ? 9 : 13),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '◆  TASK ${data.taskNumber} COMPLETE · '
          '${data.taskNumber}/${data.levelTaskCount}',
          style: TextStyle(
            color: L1PuzzleTheme.teal,
            fontFamily: 'monospace',
            fontSize: compact ? 9 : 11,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          data.completedMessage,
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

  Future<void> _showSettings() => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: L1PuzzleTheme.popup,
      title: Text('SETTINGS', style: _pixelTitleStyle(13)),
      content: const Text(
        'Puzzle controls: click a chip to fill the next blank. In drag mode, '
        'you can also drag a chip onto a blank.',
        style: TextStyle(color: L1PuzzleTheme.text, height: 1.5),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('CLOSE'),
        ),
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
