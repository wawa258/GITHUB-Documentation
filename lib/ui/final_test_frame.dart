import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../services/game_audio.dart';
import 'task_ui_style.dart';

const _background = 'assets/images/task_ui/test_system_background.svg';

/// Design frame size from `assets/images/new ui for tasks/test_system.svg`.
const _designWidth = 844.0;
const _designHeight = 390.0;

/// The phone keyboard for a final test prompt: a number pad when the
/// program asks for a number (menu choice, room, quantity, price...), the
/// normal keyboard for names, titles, dates and "row seat" pairs.
TextInputType finalTestKeyboardFor(String hint) {
  final text = hint.toLowerCase();
  if (text.contains('e.g.')) return TextInputType.text;
  const numeric = [
    'menu choice',
    'enter 1-',
    'number',
    'quantity',
    'age',
    'reading',
    'price',
    'grade',
    'change',
    ' id',
  ];
  if (numeric.any(text.contains)) {
    return const TextInputType.numberWithOptions(signed: true, decimal: true);
  }
  return TextInputType.text;
}

/// One line printed in the program terminal.
class FinalTestLine {
  const FinalTestLine(this.text, {this.input = false});

  final String text;

  /// True for what the player typed (shown white), false for program output
  /// (shown green).
  final bool input;
}

/// What the player should type right now to get through the test, and why.
/// Worked out from what they did so far, so it also leads back on track
/// after a wrong answer.
class FinalTestGuide {
  const FinalTestGuide(this.type, this.why);

  /// Exactly what to type in the answer box.
  final String type;

  /// What it does, in one short sentence.
  final String why;
}

/// The test checklist shown on the right side of a level's final test.
class FinalTestChecklist {
  const FinalTestChecklist({
    required this.description,
    required this.guide,
    required this.items,
    required this.passed,
    required this.continueKey,
    required this.onContinue,
  });

  final String description;

  /// The next thing to type; null when the program isn't asking anything.
  final FinalTestGuide? guide;
  final List<(String, bool)> items;
  final bool passed;
  final Key continueKey;
  final VoidCallback onContinue;
}

/// Shared "Run program" screen used when a level is done. Each level supplies
/// its own program logic; this widget only draws the new task UI.
class FinalTestFrame extends StatelessWidget {
  const FinalTestFrame({
    super.key,
    required this.levelLabel,
    required this.title,
    required this.level,
    required this.onBack,
    required this.runKey,
    required this.onRun,
    required this.files,
    required this.activeTab,
    required this.onTabSelected,
    required this.lines,
    required this.emptyMessage,
    required this.terminalScrollController,
    required this.inputController,
    required this.inputKey,
    required this.enterKey,
    required this.inputEnabled,
    required this.inputHint,
    required this.onSubmit,
    required this.hasRun,
    required this.finished,
    this.checklist,
  });

  static const terminalTab = 'Terminal';

  final String levelLabel;
  final String title;
  final int level;
  final VoidCallback onBack;
  final Key runKey;
  final VoidCallback onRun;
  final Map<String, String> files;
  final String activeTab;
  final ValueChanged<String> onTabSelected;
  final List<FinalTestLine> lines;
  final String emptyMessage;
  final ScrollController terminalScrollController;
  final TextEditingController inputController;
  final Key inputKey;
  final Key enterKey;
  final bool inputEnabled;
  final String inputHint;

  /// Called with the typed text only when the player taps the Enter button.
  final ValueChanged<String> onSubmit;
  final bool hasRun;
  final bool finished;
  final FinalTestChecklist? checklist;

  /// Keeps one typing row while the screen changes between its full and its
  /// typing layout. A new row would open the keyboard again every time the
  /// player closes it.
  GlobalObjectKey<_FinalTestInputRowState> get _inputRowKey =>
      GlobalObjectKey<_FinalTestInputRowState>(inputController);

  String get _status {
    if (!hasRun) return 'READY';
    if (!finished) return 'RUNNING';
    if (checklist == null) return 'FINISHED';
    return checklist!.passed ? 'PASSED' : 'FINISHED';
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: true,
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent &&
            event.logicalKey == LogicalKeyboardKey.escape) {
          onBack();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: Material(
        color: TaskUiColors.outer,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Keep the design's scale but stretch the frame to the screen's
              // shape so there are no empty bars around it.
              final aspect = constraints.maxWidth / constraints.maxHeight;
              final canvas = aspect >= _designWidth / _designHeight
                  ? Size(_designHeight * aspect, _designHeight)
                  : Size(_designWidth, _designWidth / aspect);
              final keyboard = MediaQuery.viewInsetsOf(context).bottom;
              if (keyboard > 0 && inputEnabled) {
                return _typingView(constraints, canvas, keyboard);
              }
              return FittedBox(
                fit: BoxFit.fill,
                child: SizedBox.fromSize(size: canvas, child: _canvas()),
              );
            },
          ),
        ),
      ),
    );
  }

  /// While the phone keyboard is open (it covers half of a landscape
  /// screen): the program output, the answer box and the checklist, at the
  /// same size, in the space above the keyboard.
  Widget _typingView(BoxConstraints constraints, Size canvas, double keyboard) {
    final scale = constraints.maxHeight / canvas.height;
    final visible = math.max(0.0, constraints.maxHeight - keyboard);
    // Never smaller than this (very tall keyboards): the top is cut off
    // instead, the answer box stays just above the keyboard.
    final height = math.max(visible / scale, _typingMinHeight);
    // Show the newest output, right above the answer box.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final terminal = terminalScrollController;
      if (terminal.hasClients) {
        terminal.jumpTo(terminal.position.maxScrollExtent);
      }
    });
    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        Positioned(
          key: const ValueKey('final-test-typing-view'),
          left: 0,
          right: 0,
          top: visible - height * scale,
          height: height * scale,
          child: FittedBox(
            fit: BoxFit.fill,
            child: SizedBox(
              width: canvas.width,
              height: height,
              child: ColoredBox(
                color: TaskUiColors.outer,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(26.5, 8, 26.5, 8),
                  child: _body(),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  static const _typingMinHeight = 150.0;

  Widget _canvas() => Stack(
    children: [
      Positioned.fill(child: SvgPicture.asset(_background, fit: BoxFit.fill)),
      const Positioned(
        left: 10,
        top: 10,
        right: 10,
        height: 50,
        child: ColoredBox(color: TaskUiColors.editorHeader),
      ),
      Positioned(left: 26.5, top: 17, right: 26, height: 36, child: _header()),
      Positioned(
        left: 26.5,
        top: 70.5,
        right: 26.5,
        bottom: 44.5,
        child: _body(),
      ),
      Positioned(
        left: 10.5,
        right: 10.5,
        bottom: 10.5,
        height: 23,
        child: _footer(),
      ),
    ],
  );

  Widget _header() => Row(
    children: [
      Tooltip(
        message: 'Return to room',
        child: Material(
          color: TaskUiColors.box,
          child: InkWell(
            key: const ValueKey('final-test-back'),
            onTap: () {
              GameAudio.instance.play(Sfx.back);
              onBack();
            },
            child: Container(
              width: 35,
              height: 35,
              decoration: BoxDecoration(
                border: Border.all(color: TaskUiColors.border),
              ),
              child: const Icon(
                Icons.arrow_back,
                size: 16,
                color: TaskUiColors.text,
              ),
            ),
          ),
        ),
      ),
      const SizedBox(width: 14),
      Expanded(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              levelLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: taskMono(8.5, TaskUiColors.lavender, spacing: 1.6),
            ),
            const SizedBox(height: 5),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: taskPixel(14, TaskUiColors.text),
            ),
          ],
        ),
      ),
      SizedBox(
        key: runKey,
        width: 140,
        height: 36,
        child: ElevatedButton(
          onPressed: () {
            GameAudio.instance.play(Sfx.confirm);
            onRun();
            _inputRowKey.currentState?.openKeyboard();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: TaskUiColors.yellow,
            foregroundColor: TaskUiColors.onYellow,
            elevation: 0,
            padding: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.play_arrow, size: 16),
                const SizedBox(width: 8),
                Text(
                  'Run program',
                  style: taskMono(
                    13,
                    TaskUiColors.onYellow,
                    weight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ],
  );

  Widget _body() {
    final program = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: _programPanel()),
        const SizedBox(height: 9),
        SizedBox(
          height: 39,
          child: _FinalTestInputRow(
            key: _inputRowKey,
            inputKey: inputKey,
            enterKey: enterKey,
            inputController: inputController,
            inputEnabled: inputEnabled,
            inputHint: inputHint,
            keyboardType: finalTestKeyboardFor(inputHint),
            onSubmit: onSubmit,
          ),
        ),
      ],
    );
    if (checklist == null) return program;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: program),
        const SizedBox(width: 10),
        SizedBox(width: 232, child: _checklist(checklist!)),
      ],
    );
  }

  Widget _programPanel() => Container(
    decoration: BoxDecoration(
      color: TaskUiColors.editor,
      border: Border.all(color: TaskUiColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 36,
          color: TaskUiColors.editorHeader,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final tab in [...files.keys, terminalTab]) _tab(tab),
              ],
            ),
          ),
        ),
        Expanded(child: activeTab == terminalTab ? _terminal() : _codeView()),
      ],
    ),
  );

  Widget _tab(String tab) {
    final active = tab == activeTab;
    return InkWell(
      onTap: () {
        GameAudio.instance.play(Sfx.click);
        onTabSelected(tab);
      },
      child: Container(
        constraints: const BoxConstraints(minWidth: 82),
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? TaskUiColors.editor : Colors.transparent,
          border: Border(
            bottom: BorderSide(
              color: active ? TaskUiColors.yellow : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          tab,
          style: taskMono(
            10.5,
            active ? TaskUiColors.yellow : TaskUiColors.lavender,
            weight: active ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ),
    );
  }

  Widget _terminal() {
    if (lines.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 14, 10),
        child: Text(emptyMessage, style: taskMono(11.5, TaskUiColors.lavender)),
      );
    }
    return ListView.builder(
      controller: terminalScrollController,
      padding: const EdgeInsets.fromLTRB(16, 14, 14, 10),
      itemCount: lines.length,
      itemBuilder: (context, index) {
        final line = lines[index];
        return Text(
          line.text,
          style: taskMono(
            11.5,
            line.input ? TaskUiColors.text : TaskUiColors.terminalGreen,
            height: 1.6,
          ),
        );
      },
    );
  }

  Widget _codeView() {
    final code = files[activeTab] ?? '';
    final lineCount = '\n'.allMatches(code).length + 1;
    const style = 10.5;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            List<String>.generate(lineCount, (i) => '${i + 1}').join('\n'),
            textAlign: TextAlign.right,
            style: taskMono(style, TaskUiColors.chipBorder, height: 1.5),
          ),
          const SizedBox(width: 10),
          Container(
            width: 1,
            height: lineCount * style * 1.5,
            color: TaskUiColors.border,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Text(
                code,
                style: taskMono(style, TaskUiColors.text, height: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The yellow box that always says what to do next.
  Widget _guideBox(FinalTestChecklist checklist) {
    final guide = hasRun && !finished && activeTab == terminalTab
        ? checklist.guide
        : null;
    final text = guide != null
        ? guide.why
        : !hasRun
        ? 'Tap the yellow "Run program" button at the top to start the test.'
        : finished
        ? 'The program closed too early. Still missing: '
              '${_missing(checklist)}. Tap "Run program" to start again and '
              'follow this box.'
        : 'Tap the "$terminalTab" tab to go back to the running program.';
    return Container(
      key: const ValueKey('final-test-guide'),
      padding: const EdgeInsets.fromLTRB(9, 7, 9, 8),
      decoration: BoxDecoration(
        color: TaskUiColors.yellow.withValues(alpha: 0.1),
        border: Border.all(color: TaskUiColors.yellow, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'DO THIS NOW',
            style: taskMono(
              9,
              TaskUiColors.yellow,
              weight: FontWeight.w700,
              spacing: 0.8,
            ),
          ),
          const SizedBox(height: 5),
          if (guide != null) ...[
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              runSpacing: 4,
              children: [
                Text('Type', style: taskBody(11, TaskUiColors.text)),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  color: TaskUiColors.yellow,
                  child: Text(
                    guide.type,
                    key: const ValueKey('final-test-guide-type'),
                    style: taskMono(
                      12,
                      TaskUiColors.onYellow,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
                Text('and tap Enter', style: taskBody(11, TaskUiColors.text)),
              ],
            ),
            const SizedBox(height: 4),
          ],
          Text(
            text,
            key: const ValueKey('final-test-guide-text'),
            style: taskBody(10, TaskUiColors.text, height: 1.3),
          ),
        ],
      ),
    );
  }

  static String _missing(FinalTestChecklist checklist) {
    for (final (label, done) in checklist.items) {
      if (!done) return label;
    }
    return 'one of the steps';
  }

  Widget _checklist(FinalTestChecklist checklist) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: TaskUiColors.editor,
      border: Border.all(color: TaskUiColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!checklist.passed) ...[
          _guideBox(checklist),
          const SizedBox(height: 8),
        ],
        Row(
          children: [
            Expanded(
              child: Text(
                'TEST CHECKLIST',
                style: taskMono(
                  10.5,
                  TaskUiColors.yellow,
                  weight: FontWeight.w700,
                  spacing: 0.8,
                ),
              ),
            ),
            Text(
              '${checklist.items.where((item) => item.$2).length}'
              '/${checklist.items.length}',
              style: taskMono(
                10.5,
                TaskUiColors.yellow,
                weight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  checklist.description,
                  style: taskBody(9.5, TaskUiColors.lavender, height: 1.35),
                ),
                const SizedBox(height: 8),
                for (final (label, complete) in checklist.items)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          complete
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          size: 13,
                          color: complete
                              ? TaskUiColors.terminalGreen
                              : TaskUiColors.chipBorder,
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            label,
                            style: taskBody(
                              9.5,
                              complete
                                  ? TaskUiColors.text
                                  : TaskUiColors.lavender,
                              height: 1.3,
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
        if (checklist.passed) ...[
          const SizedBox(height: 6),
          Text(
            'All tests passed!',
            style: taskMono(
              10.5,
              TaskUiColors.terminalGreen,
              weight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            key: checklist.continueKey,
            height: 34,
            child: ElevatedButton(
              onPressed: () {
                GameAudio.instance.play(Sfx.confirm);
                checklist.onContinue();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: TaskUiColors.yellow,
                foregroundColor: TaskUiColors.onYellow,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              child: Row(
                children: [
                  Text(
                    'Continue',
                    style: taskMono(
                      11.5,
                      TaskUiColors.onYellow,
                      weight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  const Icon(Icons.arrow_forward, size: 15),
                ],
              ),
            ),
          ),
        ],
      ],
    ),
  );

  Widget _footer() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    decoration: BoxDecoration(
      color: TaskUiColors.box,
      border: Border.all(color: TaskUiColors.footerBorder),
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(
            'CODE. CONNECT. MAKE A DIFFERENCE.',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: taskMono(7.5, TaskUiColors.lavender, spacing: 1.2),
          ),
        ),
        Text(
          '$_status · LEVEL $level',
          style: taskMono(7.5, TaskUiColors.lavender, spacing: 1.2),
        ),
      ],
    ),
  );
}

/// The typing row of a final test. The box takes the cursor (and the phone
/// shows its keyboard) when the program starts, and keeps it after each
/// Enter while the program still waits for input. Once the player closes the
/// keyboard it stays closed until they tap the box or run the program again.
class _FinalTestInputRow extends StatefulWidget {
  const _FinalTestInputRow({
    super.key,
    required this.inputKey,
    required this.enterKey,
    required this.inputController,
    required this.inputEnabled,
    required this.inputHint,
    required this.keyboardType,
    required this.onSubmit,
  });

  final Key inputKey;
  final Key enterKey;
  final TextEditingController inputController;
  final bool inputEnabled;
  final String inputHint;
  final TextInputType keyboardType;
  final ValueChanged<String> onSubmit;

  @override
  State<_FinalTestInputRow> createState() => _FinalTestInputRowState();
}

class _FinalTestInputRowState extends State<_FinalTestInputRow> {
  /// A keyboard changing from numbers to letters can be gone for a moment;
  /// only one that stays away this long was closed by the player.
  static const _closedAfter = Duration(milliseconds: 300);

  final FocusNode _focus = FocusNode(debugLabel: 'final-test-input');
  bool _keyboardWanted = true;
  double _keyboardHeight = 0;
  Timer? _closedTimer;

  Key get inputKey => widget.inputKey;
  Key get enterKey => widget.enterKey;
  TextEditingController get inputController => widget.inputController;
  bool get inputEnabled => widget.inputEnabled;
  String get inputHint => widget.inputHint;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (_focus.hasFocus) _keyboardWanted = true;
    });
    if (inputEnabled) _focusSoon();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final height = MediaQuery.viewInsetsOf(context).bottom;
    if (height > 0) {
      _closedTimer?.cancel();
    } else if (_keyboardHeight > 0 && inputEnabled) {
      _closedTimer?.cancel();
      _closedTimer = Timer(_closedAfter, _closeKeyboard);
    }
    _keyboardHeight = height;
  }

  /// The program was started: typing begins again.
  void openKeyboard() {
    _keyboardWanted = true;
    _focusSoon();
  }

  void _closeKeyboard() {
    _keyboardWanted = false;
    _focus.unfocus();
  }

  @override
  void didUpdateWidget(covariant _FinalTestInputRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.inputEnabled && inputEnabled) _focusSoon();
  }

  void _focusSoon() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.inputEnabled && _keyboardWanted) {
        _focus.requestFocus();
      }
    });
  }

  void _submit() {
    widget.onSubmit(inputController.text);
    _focusSoon();
  }

  @override
  void dispose() {
    _closedTimer?.cancel();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: TaskUiColors.editor,
            border: Border.all(color: TaskUiColors.border),
          ),
          child: Row(
            children: [
              Text(
                '>',
                style: taskMono(
                  12.5,
                  TaskUiColors.yellow,
                  weight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  key: inputKey,
                  controller: inputController,
                  focusNode: _focus,
                  enabled: inputEnabled,
                  // Only the Enter button sends input. The keyboard's
                  // done/return key and closing the keyboard just hide it
                  // and keep the typed text in the box.
                  textInputAction: TextInputAction.done,
                  keyboardType: widget.keyboardType,
                  // Program input: no autocorrect, suggestions or capitals
                  // changing what the player typed (phone keyboards differ).
                  autocorrect: false,
                  enableSuggestions: false,
                  textCapitalization: TextCapitalization.none,
                  smartDashesType: SmartDashesType.disabled,
                  smartQuotesType: SmartQuotesType.disabled,
                  onEditingComplete: _closeKeyboard,
                  cursorColor: TaskUiColors.yellow,
                  style: taskMono(12.5, TaskUiColors.text),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    hintText: inputHint,
                    hintStyle: taskMono(12.5, TaskUiColors.lavender),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(width: 9),
      SizedBox(
        key: enterKey,
        width: 91,
        child: OutlinedButton(
          onPressed: inputEnabled ? _submit : null,
          style: OutlinedButton.styleFrom(
            backgroundColor: TaskUiColors.box,
            foregroundColor: TaskUiColors.yellow,
            disabledForegroundColor: TaskUiColors.yellow.withValues(alpha: 0.4),
            side: BorderSide(
              color: inputEnabled
                  ? TaskUiColors.yellowBorder
                  : TaskUiColors.yellowBorder.withValues(alpha: 0.4),
            ),
            padding: EdgeInsets.zero,
            shape: const RoundedRectangleBorder(),
          ),
          child: Text(
            'Enter',
            style: taskMono(
              12,
              inputEnabled
                  ? TaskUiColors.yellow
                  : TaskUiColors.yellow.withValues(alpha: 0.4),
              weight: FontWeight.w700,
            ),
          ),
        ),
      ),
    ],
  );
}
