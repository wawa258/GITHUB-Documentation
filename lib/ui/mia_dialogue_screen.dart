import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/l1_t1_dialogue.dart';
import 'computer_widgets.dart';
import 'retro_dialogue_box.dart';
import '../services/game_audio.dart';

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
    GameAudio.instance.play(Sfx.talk);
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
    GameAudio.instance.play(Sfx.back);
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
    final isLast = _lineIndex + 1 == widget.lines.length;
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
                return Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: EdgeInsets.only(bottom: compact ? 10 : 16),
                    child: SizedBox(
                      width: retroDialogueWidth(constraints.maxWidth),
                      child: RetroDialogueBox(
                        speaker: line.speaker,
                        compact: compact,
                        onClose: _cancel,
                        footer: Text(
                          '${_lineIndex + 1}/${widget.lines.length}  ·  '
                          '${isLast ? 'TAP / SPACE TO FINISH' : 'TAP / SPACE TO CONTINUE'}'
                          '  ·  ESC TO CLOSE',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: retroDialogueHint(),
                        ),
                        trailing: _finishing
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: ComputerColors.yellow,
                                ),
                              )
                            : const RetroNextArrow(),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              line.text,
                              style: retroDialogueText(compact: compact),
                            ),
                            if (_saveError case final error?) ...[
                              const SizedBox(height: 8),
                              Text(
                                error,
                                style: computerBody(
                                  12,
                                  const Color(0xFFFF8A8A),
                                  weight: FontWeight.w600,
                                ),
                              ),
                            ],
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
