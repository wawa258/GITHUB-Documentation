import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Colors from the computer design (`Computer Welcome.svg`), shared by every
/// screen of the tutorial computer: welcome, trail, lesson and test.
abstract final class ComputerColors {
  static const background = Color(0xFF0D0620);
  static const grid = Color(0xFF392063);
  static const window = Color(0xFF2A1668);
  static const card = Color(0xFF20103D);
  static const raised = Color(0xFF2E1A5C);
  static const border = Color(0xFF7E5BB8);
  static const innerBorder = Color(0xFF443073);
  static const divider = Color(0xFF4B2A9C);
  static const strip = Color(0xFF160B30);
  static const tile = Color(0xFFB794F6);
  static const onTile = Color(0xFF130A2D);
  static const yellow = Color(0xFFFFDA3E);
  static const yellowEdge = Color(0xFFC6A326);
  static const text = Color(0xFFF4EFFF);
  static const body = Color(0xFFCCBDE9);
  static const code = Color(0xFFC8BCE7);
  static const label = Color(0xFFD5BDFF);
  static const soft = Color(0xFFC6ADFF);
  static const muted = Color(0xFF7D6F9E);
  static const green = Color(0xFF43F28D);
  static const greenFill = Color(0xFF123524);
  static const dotRed = Color(0xFFFF656B);
  static const dotGreen = Color(0xFF41DC80);
  static const shadow = Color(0x99050311);
}

TextStyle computerPixel(double size, Color color, {double height = 1.3}) =>
    GoogleFonts.pressStart2p(fontSize: size, color: color, height: height);

TextStyle computerBody(
  double size,
  Color color, {
  FontWeight weight = FontWeight.w500,
  double height = 1.4,
}) => GoogleFonts.inter(
  fontSize: size,
  color: color,
  fontWeight: weight,
  height: height,
);

TextStyle computerCode(
  double size,
  Color color, {
  FontWeight weight = FontWeight.w400,
  double height = 2,
}) => GoogleFonts.jetBrainsMono(
  fontSize: size,
  color: color,
  fontWeight: weight,
  height: height,
  // Keep operators such as `==` exactly as typed.
  fontFeatures: const [
    FontFeature.disable('liga'),
    FontFeature.disable('calt'),
  ],
).copyWith(fontFamilyFallback: const ['JetBrains Mono', 'monospace']);

/// The 28 px grid drawn behind every computer screen.
class ComputerGridPainter extends CustomPainter {
  const ComputerGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = ComputerColors.background,
    );
    final line = Paint()..color = ComputerColors.grid.withValues(alpha: 0.35);
    for (double x = 0; x <= size.width; x += 28) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 1, size.height), line);
    }
    for (double y = 0; y <= size.height; y += 28) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 1), line);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Full-screen frame used by every computer screen.
///
/// The content is laid out on a canvas with the design's scale (844 × 390)
/// stretched to the screen's shape, then scaled to fill the whole screen.
class ComputerFrame extends StatelessWidget {
  const ComputerFrame({
    super.key,
    required this.label,
    required this.child,
    this.onBack,
    this.trailing,
  });

  static const designSize = Size(844, 390);
  static const _padding = EdgeInsets.fromLTRB(24, 22, 24, 22);
  static const _tileSize = Size(28, 29);

  /// Text after "CODENECT" in the header, e.g. "AT YOUR COMPUTER".
  final String label;
  final Widget child;

  /// When set, the header tile becomes a back button.
  final VoidCallback? onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ComputerColors.background,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final aspect = constraints.maxWidth / constraints.maxHeight;
          final canvas = aspect >= designSize.aspectRatio
              ? Size(designSize.height * aspect, designSize.height)
              : Size(designSize.width, designSize.width / aspect);
          final scale = constraints.maxWidth / canvas.width;
          final tileCenter = Offset(
            _padding.left + _tileSize.width / 2,
            _padding.top + _tileSize.height / 2,
          );

          return Stack(
            children: [
              Positioned.fill(
                child: FittedBox(
                  fit: BoxFit.fill,
                  child: SizedBox.fromSize(
                    size: canvas,
                    child: CustomPaint(
                      painter: const ComputerGridPainter(),
                      child: Padding(
                        padding: _padding,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SizedBox(
                              height: _tileSize.height,
                              child: _header(),
                            ),
                            const SizedBox(height: 17),
                            Expanded(child: child),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // A real 44 px touch target, whatever the canvas scale.
              if (onBack != null)
                Positioned(
                  left: tileCenter.dx * scale - 22,
                  top: tileCenter.dy * scale - 22,
                  width: 44,
                  height: 44,
                  child: Semantics(
                    button: true,
                    label: 'Back',
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: onBack,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _header() {
    return Row(
      children: [
        ExcludeSemantics(
          child: Container(
            width: _tileSize.width,
            height: _tileSize.height,
            color: ComputerColors.tile,
            child: CustomPaint(painter: _TileIconPainter(back: onBack != null)),
          ),
        ),
        const SizedBox(width: 10),
        Text('CODENECT', style: computerPixel(11, Colors.white, height: 1)),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            '/ $label',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: computerBody(
              11,
              ComputerColors.soft,
              weight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 12),
        ?trailing,
      ],
    );
  }
}

/// Draws the `< >` code icon, or a back chevron, on the header tile.
class _TileIconPainter extends CustomPainter {
  const _TileIconPainter({required this.back});

  final bool back;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = ComputerColors.onTile
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    final c = size.center(Offset.zero);
    if (back) {
      canvas.drawPath(
        Path()
          ..moveTo(c.dx + 3, c.dy - 6)
          ..lineTo(c.dx - 3.5, c.dy)
          ..lineTo(c.dx + 3, c.dy + 6),
        paint,
      );
      return;
    }
    canvas.drawPath(
      Path()
        ..moveTo(c.dx + 3, c.dy + 4.5)
        ..lineTo(c.dx + 7.5, c.dy)
        ..lineTo(c.dx + 3, c.dy - 4.5)
        ..moveTo(c.dx - 3, c.dy - 4.5)
        ..lineTo(c.dx - 7.5, c.dy)
        ..lineTo(c.dx - 3, c.dy + 4.5),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _TileIconPainter oldDelegate) =>
      oldDelegate.back != back;
}

/// Panel with a 1 px purple border, small yellow corner squares and a drop
/// shadow, as used for the windows, cards and buttons in the design.
class ComputerPanel extends StatelessWidget {
  const ComputerPanel({
    super.key,
    required this.child,
    this.color = ComputerColors.card,
    this.borderColor = ComputerColors.border,
    this.padding = EdgeInsets.zero,
    this.corners = true,
    this.shadow = true,
  });

  final Widget child;
  final Color color;
  final Color borderColor;
  final EdgeInsetsGeometry padding;
  final bool corners;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    const dot = SizedBox(
      width: 3,
      height: 3,
      child: ColoredBox(color: ComputerColors.yellow),
    );
    final panel = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: borderColor),
        boxShadow: shadow
            ? const [
                BoxShadow(color: ComputerColors.shadow, offset: Offset(0, 3)),
              ]
            : null,
      ),
      child: child,
    );
    if (!corners) return panel;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        panel,
        const Positioned(left: 0, top: 0, child: dot),
        const Positioned(right: 0, top: 0, child: dot),
        const Positioned(left: 0, bottom: 0, child: dot),
        const Positioned(right: 0, bottom: 0, child: dot),
      ],
    );
  }
}

/// Small pixel-font label, e.g. "C BASICS · TUTORIAL".
class ComputerSectionLabel extends StatelessWidget {
  const ComputerSectionLabel(this.text, {super.key, this.size = 8});

  final String text;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: computerPixel(size, ComputerColors.label, height: 1.4),
    );
  }
}

/// Big yellow button with a darker bottom edge and an optional play arrow.
class ComputerPrimaryButton extends StatelessWidget {
  const ComputerPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.showArrow = true,
    this.fontSize = 12,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool showArrow;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: Material(
        color: ComputerColors.yellow,
        child: InkWell(
          onTap: onPressed,
          highlightColor: ComputerColors.yellowEdge.withValues(alpha: 0.35),
          splashColor: Colors.transparent,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: ComputerColors.yellowEdge, width: 4),
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      maxLines: 1,
                      style: computerPixel(
                        fontSize,
                        ComputerColors.onTile,
                        height: 1,
                      ),
                    ),
                  ),
                ),
                if (showArrow && enabled)
                  const Positioned(
                    right: 24,
                    child: CustomPaint(
                      size: Size(10, 12),
                      painter: _PlayArrowPainter(),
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

class _PlayArrowPainter extends CustomPainter {
  const _PlayArrowPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..lineTo(size.width, size.height / 2)
        ..lineTo(0, size.height)
        ..close(),
      Paint()..color = ComputerColors.card,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Dark outlined button, e.g. "Leave computer".
class ComputerSecondaryButton extends StatelessWidget {
  const ComputerSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ComputerPanel(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          hoverColor: ComputerColors.raised,
          highlightColor: ComputerColors.raised,
          splashColor: Colors.transparent,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: computerBody(
                    13,
                    ComputerColors.text,
                    weight: FontWeight.w600,
                    height: 1,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bottom action row: a wide yellow button and a 170 px dark button.
class ComputerActionRow extends StatelessWidget {
  const ComputerActionRow({
    super.key,
    required this.primary,
    required this.secondary,
  });

  final Widget primary;
  final Widget secondary;

  static const height = 48.0;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: primary),
          const SizedBox(width: 12),
          SizedBox(width: 170, child: secondary),
        ],
      ),
    );
  }
}

/// Code editor window with traffic-light dots, line numbers and an output
/// strip at the bottom.
class ComputerCodeWindow extends StatelessWidget {
  const ComputerCodeWindow({
    super.key,
    required this.filename,
    required this.code,
    required this.output,
  });

  final String filename;
  final String code;
  final String output;

  @override
  Widget build(BuildContext context) {
    final lines = code.split('\n');
    final codeStyle = computerCode(11, ComputerColors.code, height: 1.85);
    return ComputerPanel(
      color: ComputerColors.window,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 33,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  const _WindowDot(ComputerColors.dotRed),
                  const SizedBox(width: 6),
                  const _WindowDot(ComputerColors.yellow),
                  const SizedBox(width: 6),
                  const _WindowDot(ComputerColors.dotGreen),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      filename,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: computerBody(
                        11,
                        ComputerColors.code,
                        weight: FontWeight.w600,
                        height: 1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: ComputerColors.background,
                border: Border.all(color: ComputerColors.innerBorder, width: 2),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(10, 4, 10, 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 14,
                      child: Text(
                        [for (var i = 1; i <= lines.length; i++) '$i']
                            .join('\n'),
                        style: codeStyle.copyWith(color: ComputerColors.muted),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Text(code, softWrap: false, style: codeStyle),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
            decoration: const BoxDecoration(
              color: ComputerColors.strip,
              border: Border(top: BorderSide(color: ComputerColors.divider)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'OUTPUT',
                  style: computerPixel(7, ComputerColors.label, height: 1),
                ),
                const SizedBox(height: 6),
                Text(
                  output,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: computerCode(
                    11,
                    ComputerColors.green,
                    weight: FontWeight.w700,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WindowDot extends StatelessWidget {
  const _WindowDot(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 9,
      height: 9,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

/// Text that shows as many whole lines as fit in its box, then an ellipsis.
class ComputerFitText extends StatelessWidget {
  const ComputerFitText(this.text, {super.key, required this.style});

  final InlineSpan text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final lineHeight = (style.fontSize ?? 14) * (style.height ?? 1.2);
        final lines = constraints.maxHeight.isFinite
            ? math.max(1, (constraints.maxHeight / lineHeight).floor())
            : null;
        return Text.rich(
          text,
          style: style,
          maxLines: lines,
          overflow: TextOverflow.ellipsis,
        );
      },
    );
  }
}

/// Centers [child] vertically, scrolling if it is taller than the space.
class ComputerCenteredScroll extends StatelessWidget {
  const ComputerCenteredScroll({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(child: child),
        ),
      ),
    );
  }
}

/// Feedback popup in the computer style ("WRONG ANSWER", "NO ANSWER", ...).
class ComputerMessageDialog extends StatelessWidget {
  const ComputerMessageDialog({
    super.key,
    required this.title,
    required this.action,
    required this.onPressed,
    this.message,
    this.icon = Icons.info_outline,
  });

  final String title;
  final String? message;
  final String action;
  final VoidCallback onPressed;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(24),
      shape: const RoundedRectangleBorder(),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 340,
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: ComputerPanel(
          color: ComputerColors.window,
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  color: ComputerColors.tile,
                  child: Icon(icon, color: ComputerColors.onTile, size: 22),
                ),
                const SizedBox(height: 14),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: computerPixel(11, ComputerColors.text, height: 1.5),
                ),
                if (message case final message?) ...[
                  const SizedBox(height: 12),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: computerBody(13, ComputerColors.body, height: 1.5),
                  ),
                ],
                const SizedBox(height: 18),
                SizedBox(
                  height: 42,
                  width: double.infinity,
                  child: ComputerPrimaryButton(
                    label: action,
                    fontSize: 10,
                    showArrow: false,
                    onPressed: onPressed,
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
