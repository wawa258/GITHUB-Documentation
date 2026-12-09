import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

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
  static const joystickRing = Color(0xFF8F6BFF);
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
              onTap: onPressed,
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
        onTap: onPressed,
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

/// Visual of the movement joystick: ring, dashed guide, arrows and the yellow
/// knob moved by [knobOffset].
class HudJoystickFace extends StatelessWidget {
  const HudJoystickFace({
    super.key,
    required this.size,
    required this.knobSize,
    required this.knobOffset,
  });

  final double size;
  final double knobSize;
  final Offset knobOffset;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: const _JoystickBasePainter(),
        child: Center(
          child: Transform.translate(
            offset: knobOffset,
            child: SizedBox.square(
              dimension: knobSize + 4,
              child: const CustomPaint(painter: _JoystickKnobPainter()),
            ),
          ),
        ),
      ),
    );
  }
}

class _JoystickBasePainter extends CustomPainter {
  const _JoystickBasePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 1;
    canvas.drawCircle(
      center + const Offset(0, 3),
      radius,
      Paint()..color = HudColors.shadow,
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()..color = HudColors.ink.withValues(alpha: 0.9),
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = HudColors.joystickRing
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    _drawDashedCircle(
      canvas,
      center,
      radius * 0.74,
      Paint()
        ..color = HudColors.deepBorder
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
      dashCount: 40,
    );
    final arrow = Paint()..color = HudColors.joystickRing;
    final reach = radius * 0.8;
    final half = radius * 0.11;
    for (var i = 0; i < 4; i++) {
      final angle = i * math.pi / 2;
      final direction = Offset(math.cos(angle), math.sin(angle));
      final normal = Offset(-direction.dy, direction.dx);
      final tip = center + direction * (reach + half);
      final base = center + direction * (reach - half * 0.4);
      canvas.drawPath(
        Path()
          ..moveTo(tip.dx, tip.dy)
          ..lineTo(base.dx + normal.dx * half, base.dy + normal.dy * half)
          ..lineTo(base.dx - normal.dx * half, base.dy - normal.dy * half)
          ..close(),
        arrow,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _JoystickBasePainter oldDelegate) => false;
}

class _JoystickKnobPainter extends CustomPainter {
  const _JoystickKnobPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final radius = (size.width - 4) / 2;
    final center = Offset(size.width / 2, radius + 1.5);
    canvas.drawCircle(
      center + const Offset(0, 4),
      radius + 1.5,
      Paint()..color = const Color(0x8005030D),
    );
    canvas.drawCircle(center, radius, Paint()..color = HudColors.yellow);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = HudColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: center + Offset(-radius * 0.12, -radius * 0.57),
        width: radius * 0.86,
        height: radius * 0.35,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.55),
    );
    // Pixel "+" grip in the middle of the knob.
    final grip = Paint()..color = HudColors.yellowShade.withValues(alpha: 0.7);
    final arm = radius * 0.36;
    final thick = radius * 0.13;
    canvas.drawRect(
      Rect.fromCenter(center: center, width: arm * 2, height: thick),
      grip,
    );
    canvas.drawRect(
      Rect.fromCenter(center: center, width: thick, height: arm * 2),
      grip,
    );
  }

  @override
  bool shouldRepaint(covariant _JoystickKnobPainter oldDelegate) => false;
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
