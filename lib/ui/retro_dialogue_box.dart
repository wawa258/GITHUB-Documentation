import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'computer_widgets.dart';

/// Speaker names that belong to the player. Their name tag is lavender
/// instead of yellow so it is easy to see who is talking.
const _playerSpeakers = {'you', 'player', 'player_01'};

/// Width of a dialogue box for the given screen width.
double retroDialogueWidth(double screenWidth) =>
    math.min(math.max(0.0, screenWidth - 48), 680.0);

/// Text style for the words inside a dialogue box.
TextStyle retroDialogueText({bool compact = false}) => computerBody(
  compact ? 14 : 16,
  ComputerColors.text,
  weight: FontWeight.w500,
  height: 1.5,
).copyWith(decoration: TextDecoration.none);

/// Small pixel-font hint text used in dialogue footers.
TextStyle retroDialogueHint() => computerPixel(
  7,
  ComputerColors.soft,
  height: 1.4,
).copyWith(decoration: TextDecoration.none);

/// The one dialogue box style used for every conversation in the game: the
/// opening narration, the tutorial choice and all NPC dialogue.
///
/// A dark purple double frame with yellow corner squares, a name tag on the
/// top edge, the text, and a footer row for hints and the "next" arrow.
class RetroDialogueBox extends StatelessWidget {
  const RetroDialogueBox({
    super.key,
    required this.child,
    this.speaker,
    this.footer,
    this.trailing,
    this.onClose,
    this.compact = false,
  });

  final Widget child;
  final String? speaker;
  final Widget? footer;
  final Widget? trailing;
  final VoidCallback? onClose;
  final bool compact;

  static const _tagOverlap = 13.0;

  @override
  Widget build(BuildContext context) {
    final name = speaker;
    final isPlayer =
        name != null && _playerSpeakers.contains(name.trim().toLowerCase());
    final pad = compact ? 14.0 : 18.0;
    // Room for at least two lines of text, so short lines still read as a
    // proper dialogue box.
    final body = ConstrainedBox(
      constraints: BoxConstraints(minHeight: compact ? 42 : 48),
      child: child,
    );

    final box = Container(
      decoration: BoxDecoration(
        color: const Color(0xF520103D),
        border: Border.all(color: ComputerColors.border, width: 2),
        boxShadow: const [
          BoxShadow(color: ComputerColors.shadow, offset: Offset(0, 4)),
        ],
      ),
      padding: const EdgeInsets.all(3),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: ComputerColors.divider),
        ),
        padding: EdgeInsets.fromLTRB(
          pad,
          name == null ? pad : pad + 6,
          onClose == null ? pad : 8,
          compact ? 10 : 12,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (onClose != null)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: body),
                  const SizedBox(width: 8),
                  _CloseButton(onPressed: onClose!, compact: compact),
                ],
              )
            else
              body,
            if (footer != null || trailing != null) ...[
              SizedBox(height: compact ? 8 : 10),
              Padding(
                padding: EdgeInsets.only(right: onClose == null ? 0 : pad - 8),
                child: Row(
                  children: [
                    Expanded(child: footer ?? const SizedBox.shrink()),
                    if (trailing case final trailing?) ...[
                      const SizedBox(width: 10),
                      trailing,
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );

    return Padding(
      padding: EdgeInsets.only(top: name == null ? 0 : _tagOverlap),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          box,
          const Positioned(left: 0, top: 0, child: _Corner()),
          const Positioned(right: 0, top: 0, child: _Corner()),
          const Positioned(left: 0, bottom: 0, child: _Corner()),
          const Positioned(right: 0, bottom: 0, child: _Corner()),
          if (name != null)
            Positioned(
              left: pad,
              top: -_tagOverlap,
              child: _NameTag(name: name, isPlayer: isPlayer, compact: compact),
            ),
        ],
      ),
    );
  }
}

class _Corner extends StatelessWidget {
  const _Corner();

  @override
  Widget build(BuildContext context) => const SizedBox(
    width: 4,
    height: 4,
    child: ColoredBox(color: ComputerColors.yellow),
  );
}

class _NameTag extends StatelessWidget {
  const _NameTag({
    required this.name,
    required this.isPlayer,
    required this.compact,
  });

  final String name;
  final bool isPlayer;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(10, compact ? 6 : 7, 10, compact ? 5 : 6),
      decoration: BoxDecoration(
        color: isPlayer ? ComputerColors.tile : ComputerColors.yellow,
        border: Border(
          bottom: BorderSide(
            color: isPlayer ? ComputerColors.border : ComputerColors.yellowEdge,
            width: 3,
          ),
        ),
        boxShadow: const [
          BoxShadow(color: ComputerColors.shadow, offset: Offset(0, 2)),
        ],
      ),
      child: Text(
        name.toUpperCase(),
        style: computerPixel(
          compact ? 8 : 9,
          ComputerColors.onTile,
          height: 1,
        ).copyWith(decoration: TextDecoration.none),
      ),
    );
  }
}

class _CloseButton extends StatelessWidget {
  const _CloseButton({required this.onPressed, required this.compact});

  final VoidCallback onPressed;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final size = compact ? 28.0 : 32.0;
    return Tooltip(
      message: 'Close dialogue',
      child: Material(
        color: ComputerColors.window,
        child: InkWell(
          onTap: onPressed,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              border: Border.all(color: ComputerColors.divider),
            ),
            child: Icon(
              Icons.close,
              size: compact ? 16 : 18,
              color: ComputerColors.soft,
            ),
          ),
        ),
      ),
    );
  }
}

/// Yellow "next" arrow shown in the bottom-right corner of a dialogue box.
class RetroNextArrow extends StatelessWidget {
  const RetroNextArrow({super.key});

  @override
  Widget build(BuildContext context) =>
      const CustomPaint(size: Size(14, 10), painter: _DownTrianglePainter());
}

class _DownTrianglePainter extends CustomPainter {
  const _DownTrianglePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = ComputerColors.yellow);
  }

  @override
  bool shouldRepaint(covariant _DownTrianglePainter oldDelegate) => false;
}
