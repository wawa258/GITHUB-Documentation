import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/game_audio.dart';

/// Colors from the gameplay HUD designs in
/// `assets/images/new ui for gameplay HUD/`.
abstract final class HudColors {
  static const panel = Color(0xF020103D);
  static const panelBorder = Color(0xFF7E5BB8);
  static const deep = Color(0xFF2A1668);
  static const deepBorder = Color(0xFF4B2A9C);
  static const ink = Color(0xFF20103D);
  static const yellow = Color(0xFFFFDA3E);
  static const yellowIcon = Color(0xFFFFD34E);
  static const yellowShade = Color(0xFF8A6A10);
  static const text = Color(0xFFF4EFFF);
  static const label = Color(0xFFD9CBFC);
  static const soft = Color(0xFFC6ADFF);
  static const shadow = Color(0x99050311);
  static const dim = Color(0x9E0D0620);

  // Quest journal.
  static const journal = Color(0xFF110B21);
  static const journalBorder = Color(0xFF6E4FB0);
  static const journalCard = Color(0xFF1B132B);
  static const journalRaised = Color(0xFF211733);
  static const journalLine = Color(0xFF44305F);
  static const journalHighlightBorder = Color(0xFF73543B);
  static const journalAccent = Color(0xFFB496FF);
  static const journalMuted = Color(0xFFB8ACD0);
  static const journalText = Color(0xFFF6F1FF);
  static const journalChip = Color(0xFF37284E);
  static const journalTrack = Color(0xFF3A2A52);
  static const journalGreen = Color(0xFFA7EDBB);
  static const journalInk = Color(0xFF171024);
}

TextStyle hudPixel(double size, Color color) =>
    GoogleFonts.pressStart2p(fontSize: size, color: color, height: 1.2);

TextStyle hudBody(
  double size,
  Color color, {
  FontWeight weight = FontWeight.w500,
  double height = 1.3,
}) => GoogleFonts.inter(
  fontSize: size,
  color: color,
  fontWeight: weight,
  height: height,
);

/// Purple HUD panel with the small yellow corner squares from the design.
class HudPanel extends StatelessWidget {
  const HudPanel({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.borderColor = HudColors.panelBorder,
    this.borderWidth = 1,
    this.corners = true,
    this.width,
    this.height,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color borderColor;
  final double borderWidth;
  final bool corners;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    const dot = SizedBox(
      width: 3,
      height: 3,
      child: ColoredBox(color: HudColors.yellow),
    );
    final panel = Container(
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        color: HudColors.panel,
        border: Border.all(color: borderColor, width: borderWidth),
        boxShadow: const [
          BoxShadow(color: HudColors.shadow, offset: Offset(0, 3)),
        ],
      ),
      child: child,
    );
    if (!corners) return panel;
    return Stack(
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

/// Square MENU / TASKS button on the right side of the HUD.
class HudIconButton extends StatelessWidget {
  const HudIconButton({
    super.key,
    required this.tooltip,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.iconColor = HudColors.text,
    this.badge,
    this.active = false,
  });

  final String tooltip;
  final String label;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onPressed;
  final int? badge;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final count = badge;
    return Tooltip(
      message: tooltip,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                GameAudio.instance.play(Sfx.click);
                onPressed();
              },
              child: HudPanel(
                width: 56,
                height: 58,
                borderColor: active ? HudColors.yellow : HudColors.panelBorder,
                borderWidth: active ? 2 : 1,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: 24, color: iconColor),
                    const SizedBox(height: 7),
                    Text(label, style: hudPixel(6, HudColors.label)),
                  ],
                ),
              ),
            ),
          ),
          if (count != null && count > 0)
            Positioned(
              right: -6,
              top: -6,
              child: IgnorePointer(
                child: Container(
                  constraints: const BoxConstraints(minWidth: 19),
                  height: 19,
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: HudColors.yellow,
                    border: Border.all(color: HudColors.ink, width: 2),
                  ),
                  child: Text('$count', style: hudPixel(6.5, HudColors.ink)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Big round yellow action button (USE / TALK / ENTER / EXIT).
class HudUseButton extends StatelessWidget {
  const HudUseButton({super.key, required this.label, required this.onPressed});

  static const size = 96.0;

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed == null
            ? null
            : () {
                GameAudio.instance.play(Sfx.click);
                onPressed!();
              },
        child: AnimatedOpacity(
          opacity: enabled ? 1 : 0.45,
          duration: const Duration(milliseconds: 150),
          child: SizedBox.square(
            dimension: size,
            child: CustomPaint(
              painter: const _UseButtonPainter(),
              child: Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Text(label, style: hudPixel(13, HudColors.ink)),
                    ),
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

class _UseButtonPainter extends CustomPainter {
  const _UseButtonPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final scale = size.width / 96;
    canvas.drawCircle(
      center,
      48 * scale,
      Paint()..color = HudColors.yellow.withValues(alpha: 0.08),
    );
    _drawDashedCircle(
      canvas,
      center,
      46.5 * scale,
      Paint()
        ..color = HudColors.yellow.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2 * scale,
      dashCount: 36,
    );
    canvas.drawCircle(
      center + Offset(0, 4 * scale),
      37 * scale,
      Paint()..color = HudColors.yellowShade,
    );
    canvas.drawCircle(center, 35.5 * scale, Paint()..color = HudColors.yellow);
    canvas.drawCircle(
      center,
      35.5 * scale,
      Paint()
        ..color = HudColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3 * scale,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: center + Offset(-7 * scale, -23 * scale),
        width: 30 * scale,
        height: 10 * scale,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.5),
    );
  }

  @override
  bool shouldRepaint(covariant _UseButtonPainter oldDelegate) => false;
}

void _drawDashedCircle(
  Canvas canvas,
  Offset center,
  double radius,
  Paint paint, {
  required int dashCount,
}) {
  final rect = Rect.fromCircle(center: center, radius: radius);
  final step = 2 * math.pi / dashCount;
  for (var i = 0; i < dashCount; i++) {
    canvas.drawArc(rect, i * step, step * 0.55, false, paint);
  }
}

/// Which arm of the D-pad is held.
enum DpadDirection { up, down, left, right }

/// The see-through movement D-pad: four arms in a plus shape with arrows.
/// The held arm lights up.
class HudDpadFace extends StatelessWidget {
  const HudDpadFace({super.key, required this.size, this.pressed});

  final double size;
  final DpadDirection? pressed;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(painter: _DpadPainter(pressed)),
  );
}

class _DpadPainter extends CustomPainter {
  const _DpadPainter(this.pressed);

  final DpadDirection? pressed;

  // Mostly transparent, so the game shows through.
  static const _fill = Color(0x2EFFFFFF);
  static const _fillPressed = Color(0x8CFFDA3E);
  static const _edge = Color(0x80F4EFFF);
  static const _arrow = Color(0xB3F4EFFF);
  static const _arrowPressed = Color(0xE620103D);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final arm = s / 3;
    final center = Offset(s / 2, s / 2);
    final radius = Radius.circular(arm * 0.18);

    Rect armRect(DpadDirection d) => switch (d) {
      DpadDirection.up => Rect.fromLTWH(arm, 0, arm, arm + 1),
      DpadDirection.down => Rect.fromLTWH(arm, arm * 2 - 1, arm, arm + 1),
      DpadDirection.left => Rect.fromLTWH(0, arm, arm + 1, arm),
      DpadDirection.right => Rect.fromLTWH(arm * 2 - 1, arm, arm + 1, arm),
    };

    // The plus shape, filled and outlined as one piece.
    final outline = Path.combine(
      PathOperation.union,
      Path()..addRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(arm, 0, arm, s), radius),
      ),
      Path()..addRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(0, arm, s, arm), radius),
      ),
    );
    canvas
      ..drawPath(outline, Paint()..color = _fill)
      ..drawPath(
        outline,
        Paint()
          ..color = _edge
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );

    for (final d in DpadDirection.values) {
      final rect = armRect(d);
      final held = d == pressed;
      if (held) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect.deflate(3), radius),
          Paint()..color = _fillPressed,
        );
      }
      // Arrow pointing away from the center.
      final c = rect.center;
      final h = arm * 0.2;
      final arrow = switch (d) {
        DpadDirection.up => [
          c.translate(0, -h),
          c.translate(-h, h * 0.6),
          c.translate(h, h * 0.6),
        ],
        DpadDirection.down => [
          c.translate(0, h),
          c.translate(-h, -h * 0.6),
          c.translate(h, -h * 0.6),
        ],
        DpadDirection.left => [
          c.translate(-h, 0),
          c.translate(h * 0.6, -h),
          c.translate(h * 0.6, h),
        ],
        DpadDirection.right => [
          c.translate(h, 0),
          c.translate(-h * 0.6, -h),
          c.translate(-h * 0.6, h),
        ],
      };
      canvas.drawPath(
        Path()..addPolygon(arrow, true),
        Paint()..color = held ? _arrowPressed : _arrow,
      );
    }

    // Center dot.
    canvas.drawCircle(center, arm * 0.16, Paint()..color = _edge);
  }

  @override
  bool shouldRepaint(_DpadPainter old) => old.pressed != pressed;
}

/// The on-screen D-pad for walking. Touching an arm walks that way; the
/// finger can slide between arms without lifting. [onChanged] gets the held
/// direction, or null when nothing is held.
class MovementDpad extends StatefulWidget {
  const MovementDpad({super.key, required this.onChanged});

  static const size = 132.0;

  final ValueChanged<DpadDirection?> onChanged;

  @override
  State<MovementDpad> createState() => MovementDpadState();
}

class MovementDpadState extends State<MovementDpad> {
  static const _deadZone = MovementDpad.size * 0.12;

  DpadDirection? _pressed;
  int? _pointer;
  bool _blockedUntilRelease = false;

  /// The arm being held, if any.
  DpadDirection? get pressed => _pressed;

  /// Stops walking, e.g. when a popup opens. A finger still on the pad has
  /// to lift before it walks again.
  void clearMovement() {
    _blockedUntilRelease = _pointer != null;
    _set(null, always: true);
  }

  void _set(DpadDirection? direction, {bool always = false}) {
    if (direction == _pressed && !always) return;
    if (direction != _pressed) setState(() => _pressed = direction);
    widget.onChanged(direction);
  }

  DpadDirection? _directionAt(Offset position) {
    const half = MovementDpad.size / 2;
    final delta = position - const Offset(half, half);
    if (delta.distance < _deadZone) return null;
    if (delta.dx.abs() > delta.dy.abs()) {
      return delta.dx > 0 ? DpadDirection.right : DpadDirection.left;
    }
    return delta.dy > 0 ? DpadDirection.down : DpadDirection.up;
  }

  void _down(PointerDownEvent event) {
    if (_pointer != null) return;
    _pointer = event.pointer;
    _move(event.localPosition);
  }

  void _move(Offset position) {
    if (_blockedUntilRelease) return;
    _set(_directionAt(position));
  }

  void _up(PointerEvent event) {
    if (event.pointer != _pointer) return;
    _pointer = null;
    _blockedUntilRelease = false;
    _set(null, always: true);
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Movement D-pad',
    child: Listener(
      key: const ValueKey('movement-dpad'),
      behavior: HitTestBehavior.opaque,
      onPointerDown: _down,
      onPointerMove: (event) {
        if (event.pointer == _pointer) _move(event.localPosition);
      },
      onPointerUp: _up,
      onPointerCancel: _up,
      child: HudDpadFace(size: MovementDpad.size, pressed: _pressed),
    ),
  );
}
