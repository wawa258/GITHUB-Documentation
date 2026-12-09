import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/helper_bot_data.dart';
import 'task_ui_style.dart';

/// Opens the Helper Bot over a task.
Future<void> showHelperBot(
  BuildContext context, {
  required List<HelperSection> sections,
}) => showDialog<void>(
  context: context,
  builder: (context) => HelperBotPanel(sections: sections),
);

/// The Helper Bot: lists a task's answer options (and code), and explains
/// the one the player taps.
class HelperBotPanel extends StatefulWidget {
  const HelperBotPanel({super.key, required this.sections});

  final List<HelperSection> sections;

  @override
  State<HelperBotPanel> createState() => _HelperBotPanelState();
}

class _HelperBotPanelState extends State<HelperBotPanel> {
  HelperTopic? _topic;

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final topic = _topic;
    return Dialog(
      key: const ValueKey('helper-bot-panel'),
      backgroundColor: TaskUiColors.box,
      insetPadding: const EdgeInsets.all(12),
      shape: const RoundedRectangleBorder(
        side: BorderSide(color: TaskUiColors.chipBorder, width: 1.5),
        borderRadius: BorderRadius.all(Radius.circular(2)),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 480,
          maxHeight: screen.height * 0.9,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _header(),
              const SizedBox(height: 12),
              _speech(
                topic != null
                    ? 'Here is what "${topic.label}" is for.'
                    : widget.sections.isEmpty
                    ? "This one is easy enough. You've got this, try it on "
                          'your own!'
                    : "Tap an option and I'll tell you what it is and when "
                          "it's used.",
              ),
              const SizedBox(height: 12),
              Flexible(
                child: SingleChildScrollView(
                  child: topic == null ? _list() : _detail(topic),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() => Row(
    children: [
      Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: TaskUiColors.editorHeader,
          border: Border.all(color: TaskUiColors.border),
        ),
        padding: const EdgeInsets.all(4),
        child: const CustomPaint(painter: HelperBotFacePainter()),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('HELPER BOT', style: taskPixel(12, TaskUiColors.yellow)),
            const SizedBox(height: 4),
            Text(
              'Code explainer',
              style: taskMono(9, TaskUiColors.lavender, spacing: 0.6),
            ),
          ],
        ),
      ),
      Tooltip(
        message: 'Close',
        child: InkWell(
          key: const ValueKey('helper-bot-close'),
          onTap: () => Navigator.of(context).pop(),
          child: Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              border: Border.all(color: TaskUiColors.border),
            ),
            child: const Icon(Icons.close, size: 16, color: TaskUiColors.text),
          ),
        ),
      ),
    ],
  );

  Widget _speech(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    decoration: BoxDecoration(
      color: TaskUiColors.editor,
      border: Border.all(color: TaskUiColors.border),
    ),
    child: Text(text, style: taskBody(12.5, TaskUiColors.text)),
  );

  Widget _list() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final section in widget.sections) ...[
        Text(
          section.heading,
          style: taskMono(
            9.5,
            TaskUiColors.lavender,
            weight: FontWeight.w700,
            spacing: 1,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [for (final topic in section.topics) _optionButton(topic)],
        ),
        const SizedBox(height: 14),
      ],
    ],
  );

  Widget _optionButton(HelperTopic topic) => Material(
    color: TaskUiColors.editorHeader,
    child: InkWell(
      key: ValueKey('helper-option-${topic.label}'),
      onTap: () => setState(() => _topic = topic),
      child: Container(
        constraints: const BoxConstraints(minHeight: 32, minWidth: 40),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          border: Border.all(color: TaskUiColors.chipBorder),
        ),
        child: Text(
          topic.label,
          style: taskMono(12, TaskUiColors.text, weight: FontWeight.w700),
        ),
      ),
    ),
  );

  Widget _detail(HelperTopic topic) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Align(
        alignment: Alignment.centerLeft,
        child: InkWell(
          key: const ValueKey('helper-bot-back'),
          onTap: () => setState(() => _topic = null),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.arrow_back,
                  size: 14,
                  color: TaskUiColors.lavender,
                ),
                const SizedBox(width: 6),
                Text(
                  'ALL OPTIONS',
                  style: taskMono(9.5, TaskUiColors.lavender, spacing: 1),
                ),
              ],
            ),
          ),
        ),
      ),
      const SizedBox(height: 8),
      Text(
        topic.title,
        style: taskMono(14, TaskUiColors.yellow, weight: FontWeight.w700),
      ),
      const SizedBox(height: 10),
      _part('WHAT IT IS', topic.what),
      if (topic.when case final usage?) _part('WHEN TO USE', usage),
      if (topic.example case final example?) ...[
        _heading('EXAMPLE'),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: TaskUiColors.editor,
            border: Border.all(color: TaskUiColors.border),
          ),
          child: Text(example, style: taskMono(12, TaskUiColors.string)),
        ),
        const SizedBox(height: 10),
      ],
      if (topic.warning case final warning?)
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            border: Border.all(color: TaskUiColors.yellowBorder),
            color: TaskUiColors.editorHeader,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                size: 16,
                color: TaskUiColors.yellow,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(warning, style: taskBody(12, TaskUiColors.text)),
              ),
            ],
          ),
        ),
    ],
  );

  Widget _heading(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Text(
      text,
      style: taskMono(
        9,
        TaskUiColors.lavender,
        weight: FontWeight.w700,
        spacing: 1,
      ),
    ),
  );

  Widget _part(String heading, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _heading(heading),
        Text(
          text,
          style: GoogleFonts.inter(
            color: TaskUiColors.text,
            fontSize: 13,
            height: 1.45,
          ),
        ),
      ],
    ),
  );
}

/// A small pixel-art robot face for the Helper Bot.
class HelperBotFacePainter extends CustomPainter {
  const HelperBotFacePainter();

  static const _rows = [
    '.....yy.....',
    '.....yy.....',
    '..llllllll..',
    '.lLLLLLLLLl.',
    '.lLeeLLeeLl.',
    '.lLeeLLeeLl.',
    'llLLLLLLLLll',
    'llLLmmmmLLll',
    '.lLLLLLLLLl.',
    '..llllllll..',
    '...l....l...',
    '..ll....ll..',
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.shortestSide / _rows.length;
    const colors = {
      'y': TaskUiColors.yellow,
      'l': Color(0xFF6E4FB0),
      'L': TaskUiColors.lavender,
      'e': TaskUiColors.terminalGreen,
      'm': TaskUiColors.onYellow,
    };
    for (var y = 0; y < _rows.length; y++) {
      for (var x = 0; x < _rows[y].length; x++) {
        final color = colors[_rows[y][x]];
        if (color == null) continue;
        canvas.drawRect(
          Rect.fromLTWH(x * cell, y * cell, cell + 0.2, cell + 0.2),
          Paint()..color = color,
        );
      }
    }
  }

  @override
  bool shouldRepaint(HelperBotFacePainter oldDelegate) => false;
}
