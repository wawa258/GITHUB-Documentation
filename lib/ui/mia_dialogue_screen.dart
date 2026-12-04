import 'dart:math' as math;
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/l1_t1_dialogue.dart';
import 'l1_puzzle_theme.dart';

class MiaDialogueScreen extends StatefulWidget {
  const MiaDialogueScreen({
    super.key,
    required this.lines,
    required this.onFinished,
    required this.onCancel,
    this.onPause,
  }) : assert(lines.length > 0);

  final List<DialogueLine> lines;
  final Future<void> Function() onFinished;
  final VoidCallback onCancel;
  final VoidCallback? onPause;

  @override
  State<MiaDialogueScreen> createState() => _MiaDialogueScreenState();
}

class _MiaDialogueScreenState extends State<MiaDialogueScreen> {
  final FocusNode _focusNode = FocusNode(debugLabel: 'Mia dialogue');
  int _lineIndex = 0;
  bool _finished = false;
  bool _finishing = false;
  String? _saveError;

  Future<void> _advance() async {
    if (_finished || _finishing) return;
    if (_lineIndex + 1 == widget.lines.length) {
      setState(() {
        _finishing = true;
        _saveError = null;
      });
      try {
        await widget.onFinished();
        _finished = true;
      } catch (error, stackTrace) {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stackTrace,
            library: 'Mia dialogue',
            context: ErrorDescription('while saving dialogue progress'),
          ),
        );
        if (mounted) {
          setState(() {
            _finishing = false;
            _saveError = 'Could not save progress. Tap to retry.';
          });
        }
      }
      return;
    }
    setState(() => _lineIndex++);
  }

  void _cancel() {
    if (_finished) return;
    _finished = true;
    widget.onCancel();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape) {
      if (widget.onPause case final onPause?) {
        onPause();
      } else {
        _cancel();
      }
      return KeyEventResult.handled;
    }
    if (event is KeyDownEvent &&
        (event.logicalKey == LogicalKeyboardKey.space ||
            event.logicalKey == LogicalKeyboardKey.enter ||
            event.logicalKey == LogicalKeyboardKey.numpadEnter)) {
      unawaited(_advance());
    }
    return KeyEventResult.handled;
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final line = widget.lines[_lineIndex];
    return Focus(
      autofocus: true,
      focusNode: _focusNode,
      onKeyEvent: _onKey,
      child: Material(
        color: Colors.black54,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => unawaited(_advance()),
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact =
                    constraints.maxHeight < 420 || constraints.maxWidth < 480;
                final width = math.min(
                  560.0,
                  math.max(0.0, constraints.maxWidth - 24),
                );
                return Align(
                  alignment: Alignment.bottomCenter,
                  child: SizedBox(
                    width: width,
                    child: Container(
                      margin: EdgeInsets.symmetric(vertical: compact ? 8 : 12),
                      padding: const EdgeInsets.all(2),
                      color: L1PuzzleTheme.lavender,
                      child: Container(
                        color: L1PuzzleTheme.popup,
                        padding: EdgeInsets.symmetric(
                          horizontal: compact ? 12 : 16,
                          vertical: compact ? 8 : 12,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  line.speaker.toUpperCase(),
                                  style: GoogleFonts.pressStart2p(
                                    color: L1PuzzleTheme.lavender,
                                    fontSize: compact ? 9 : 10,
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Close dialogue',
                                  onPressed: _cancel,
                                  icon: const Icon(Icons.close),
                                  color: L1PuzzleTheme.muted,
                                  visualDensity: VisualDensity.compact,
                                  constraints: BoxConstraints.tightFor(
                                    width: compact ? 30 : 36,
                                    height: compact ? 30 : 36,
                                  ),
                                  padding: EdgeInsets.zero,
                                ),
                              ],
                            ),
                            SizedBox(height: compact ? 4 : 8),
                            Text(
                              line.text,
                              style: TextStyle(
                                color: L1PuzzleTheme.text,
                                fontSize: compact ? 14 : 16,
                                height: 1.4,
                              ),
                            ),
                            if (_saveError != null) ...[
                              const SizedBox(height: 6),
                              Text(
                                _saveError!,
                                style: const TextStyle(
                                  color: L1PuzzleTheme.red,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                            SizedBox(height: compact ? 6 : 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                '${_lineIndex + 1}/${widget.lines.length}  ·  CLICK / SPACE · ESC TO CLOSE',
                                style: TextStyle(
                                  color: L1PuzzleTheme.muted,
                                  fontFamily: 'monospace',
                                  fontSize: compact ? 8 : 9,
                                ),
                                textAlign: TextAlign.right,
                              ),
                            ),
                          ],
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
