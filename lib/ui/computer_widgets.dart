import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

abstract final class ComputerColors {
  static const purpleBackground = Color(0xFF150D2B);
  static const purpleBorder = Color(0xFF8B5CF6);
  static const purpleLight = Color(0xFFA78BFA);
  static const yellow = Color(0xFFFFD93D);
  static const yellowEdge = Color(0xFFD9A800);
  static const green = Color(0xFF4ADE80);
  static const codeBackground = Color(0xFF120A26);
  static const buttonBackground = Color(0xFF0F0A1F);
}

class ComputerGridPainter extends CustomPainter {
  const ComputerGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = ComputerColors.purpleBackground,
    );

    final linePaint = Paint()
      ..color = const Color(0xFF2A1B52)
      ..strokeWidth = 1;

    for (double x = 0; x <= size.width; x += 24) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), linePaint);
    }
    for (double y = 0; y <= size.height; y += 24) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class ComputerHeader extends StatelessWidget {
  const ComputerHeader({super.key, required this.rightLabel});

  final String rightLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: ComputerColors.purpleLight,
            border: Border.all(color: const Color(0xFFC4B5FD), width: 1),
          ),
          child: const Text(
            '<>',
            style: TextStyle(
              color: ComputerColors.purpleBackground,
              fontFamily: 'monospace',
              fontWeight: FontWeight.w900,
              fontSize: 13,
            ),
          ),
        ),
        const SizedBox(width: 8),
        const Text(
          'CODENECT',
          style: TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w900,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          rightLabel,
          style: const TextStyle(
            color: ComputerColors.purpleLight,
            fontSize: 9,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
        const Spacer(),
        const Text(
          'PLAYER_01',
          style: TextStyle(
            color: Color(0xFFE9E3FF),
            fontSize: 9,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(width: 10),
        Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: ComputerColors.purpleBackground,
            border: Border.all(color: ComputerColors.purpleBorder, width: 2),
          ),
          // TODO: Add sun/theme action.
          child: const Icon(
            Icons.wb_sunny_outlined,
            color: ComputerColors.purpleLight,
            size: 20,
          ),
        ),
      ],
    );
  }
}

class PixelYellowButton extends StatelessWidget {
  const PixelYellowButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: ComputerColors.yellowEdge, width: 4),
        ),
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: ComputerColors.yellow,
          foregroundColor: ComputerColors.purpleBackground,
          elevation: 0,
          padding: EdgeInsets.zero,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        ),
        child: Text(
          label,
          style: GoogleFonts.pressStart2p(fontSize: 11, letterSpacing: 1),
        ),
      ),
    );
  }
}

class RetroOutlinedButton extends StatelessWidget {
  const RetroOutlinedButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: ComputerColors.buttonBackground,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: EdgeInsets.zero,
        side: const BorderSide(color: ComputerColors.purpleBorder, width: 2),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11),
        ),
      ),
    );
  }
}
