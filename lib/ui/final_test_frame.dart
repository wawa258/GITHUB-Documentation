import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../services/game_audio.dart';
import 'task_ui_style.dart';

const _background = 'assets/images/task_ui/test_system_background.svg';

/// Design frame size from `assets/images/new ui for tasks/test_system.svg`.
const _designWidth = 844.0;
const _designHeight = 390.0;

/// One line printed in the program terminal.
class FinalTestLine {
  const FinalTestLine(this.text, {this.input = false});

  final String text;

  /// True for what the player typed (shown white), false for program output
  /// (shown green).
  final bool input;
}

/// The test checklist shown on the right side of a level's final test.
class FinalTestChecklist {
  const FinalTestChecklist({
    required this.description,
    required this.items,
    required this.passed,
    required this.continueKey,
    required this.onContinue,
  });

  final String description;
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
            inputKey: inputKey,
            enterKey: enterKey,
            inputController: inputController,
            inputEnabled: inputEnabled,
            inputHint: inputHint,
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

  Widget _checklist(FinalTestChecklist checklist) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: TaskUiColors.editor,
      border: Border.all(color: TaskUiColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'TEST CHECKLIST',
          style: taskMono(
            10.5,
            TaskUiColors.yellow,
            weight: FontWeight.w700,
            spacing: 0.8,
          ),
        ),
        const SizedBox(height: 8),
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
/// shows its keyboard) as soon as typing is possible, and keeps it after
/// each Enter while the program still waits for input.
class _FinalTestInputRow extends StatefulWidget {
  const _FinalTestInputRow({
    required this.inputKey,
    required this.enterKey,
    required this.inputController,
    required this.inputEnabled,
    required this.inputHint,
    required this.onSubmit,
  });

  final Key inputKey;
  final Key enterKey;
  final TextEditingController inputController;
  final bool inputEnabled;
  final String inputHint;
  final ValueChanged<String> onSubmit;

  @override
  State<_FinalTestInputRow> createState() => _FinalTestInputRowState();
}

class _FinalTestInputRowState extends State<_FinalTestInputRow> {
  final FocusNode _focus = FocusNode(debugLabel: 'final-test-input');

  Key get inputKey => widget.inputKey;
  Key get enterKey => widget.enterKey;
  TextEditingController get inputController => widget.inputController;
  bool get inputEnabled => widget.inputEnabled;
  String get inputHint => widget.inputHint;

  @override
  void initState() {
    super.initState();
    if (inputEnabled) _focusSoon();
  }

  @override
  void didUpdateWidget(covariant _FinalTestInputRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.inputEnabled && inputEnabled) _focusSoon();
  }

  void _focusSoon() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.inputEnabled) _focus.requestFocus();
    });
  }

  void _submit() {
    widget.onSubmit(inputController.text);
    _focusSoon();
  }

  @override
  void dispose() {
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
                  onEditingComplete: () =>
                      FocusManager.instance.primaryFocus?.unfocus(),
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
