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

class BrandTile extends StatelessWidget {
  const BrandTile({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 28,
      height: 28,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: ComputerColors.purpleLight,
          border: Border.all(color: const Color(0xFFC4B5FD), width: 1),
        ),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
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
        ),
      ),
    );
  }
}

class BackTile extends StatefulWidget {
  const BackTile({
    super.key,
    required this.onPressed,
    this.hitTargetOffset = Offset.zero,
  });

  final VoidCallback onPressed;
  final Offset hitTargetOffset;

  @override
  State<BackTile> createState() => _BackTileState();
}

class _BackTileState extends State<BackTile> {
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _hitTargetEntry;
  bool _isSchedulingHitTarget = false;
  bool _isHighlighted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hitTargetEntry != null || _isSchedulingHitTarget) return;

    _isSchedulingHitTarget = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _isSchedulingHitTarget = false;
      if (!mounted) return;

      final overlay = Overlay.maybeOf(context, rootOverlay: true);
      if (overlay == null) return;

      _hitTargetEntry = OverlayEntry(
        builder: (context) => Positioned.fill(
          child: Stack(
            children: [
              Positioned(
                left: 0,
                top: 0,
                child: CompositedTransformFollower(
                  link: _layerLink,
                  showWhenUnlinked: false,
                  targetAnchor: Alignment.center,
                  followerAnchor: Alignment.center,
                  offset: widget.hitTargetOffset,
                  child: Semantics(
                    button: true,
                    label: 'Back',
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: widget.onPressed,
                        mouseCursor: SystemMouseCursors.click,
                        onHighlightChanged: (highlighted) {
                          setState(() => _isHighlighted = highlighted);
                        },
                        child: const SizedBox(width: 44, height: 44),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
      overlay.insert(_hitTargetEntry!);
    });
  }

  @override
  void dispose() {
    _hitTargetEntry?.remove();
    _hitTargetEntry?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: SizedBox(
        width: 28,
        height: 28,
        child: ExcludeSemantics(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: _isHighlighted
                  ? const Color(0xFF9B78E2)
                  : ComputerColors.purpleLight,
              border: Border.all(color: const Color(0xFFC4B5FD), width: 1),
            ),
            child: const CustomPaint(
              painter: _BackChevronPainter(),
              child: SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
  }
}

class _BackChevronPainter extends CustomPainter {
  const _BackChevronPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = ComputerColors.purpleBackground
      ..strokeWidth = size.shortestSide * 0.16
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..moveTo(size.width * 0.64, size.height * 0.23)
      ..lineTo(size.width * 0.34, size.height * 0.5)
      ..lineTo(size.width * 0.64, size.height * 0.77);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _BackChevronPainter oldDelegate) => false;
}

class ComputerHeader extends StatelessWidget {
  const ComputerHeader({
    super.key,
    required this.rightLabel,
    this.onBack,
    this.compact,
  });

  final String rightLabel;
  final VoidCallback? onBack;
  final bool? compact;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = compact ?? constraints.maxWidth < 500;
        final gap = isCompact ? 4.0 : 8.0;

        Widget fittedLabel(String text, TextStyle style, double width) {
          return SizedBox(
            width: width,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(text, style: style),
            ),
          );
        }

        return Row(
          children: [
            SizedBox(
              width: isCompact ? 24 : 28,
              height: isCompact ? 24 : 28,
              child: onBack == null
                  ? const BrandTile()
                  : BackTile(
                      onPressed: onBack!,
                      hitTargetOffset: isCompact
                          ? const Offset(-6, 0)
                          : Offset.zero,
                    ),
            ),
            SizedBox(width: gap),
            fittedLabel(
              'CODENECT',
              TextStyle(
                color: Colors.white,
                fontSize: isCompact ? 11 : 14,
                fontWeight: FontWeight.w900,
                letterSpacing: isCompact ? 0.4 : 1,
              ),
              isCompact ? 64 : 90,
            ),
            SizedBox(width: gap),
            fittedLabel(
              rightLabel,
              TextStyle(
                color: ComputerColors.purpleLight,
                fontSize: isCompact ? 7 : 9,
                fontWeight: FontWeight.w700,
                letterSpacing: isCompact ? 0 : 0.5,
              ),
              isCompact ? 90 : 140,
            ),
            const Spacer(),
            fittedLabel(
              'PLAYER_01',
              TextStyle(
                color: const Color(0xFFE9E3FF),
                fontSize: isCompact ? 7 : 9,
                fontWeight: FontWeight.w700,
                letterSpacing: isCompact ? 0 : 0.8,
              ),
              isCompact ? 48 : 65,
            ),
            SizedBox(width: gap),
            Container(
              width: isCompact ? 28 : 36,
              height: isCompact ? 28 : 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: ComputerColors.purpleBackground,
                border: Border.all(
                  color: ComputerColors.purpleBorder,
                  width: 2,
                ),
              ),
              // TODO: Add sun/theme action.
              child: Icon(
                Icons.wb_sunny_outlined,
                color: ComputerColors.purpleLight,
                size: isCompact ? 16 : 20,
              ),
            ),
          ],
        );
      },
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
  final VoidCallback? onPressed;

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
          disabledBackgroundColor: ComputerColors.yellow,
          disabledForegroundColor: ComputerColors.purpleBackground,
          elevation: 0,
          minimumSize: const Size(0, 34),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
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
        minimumSize: const Size(0, 32),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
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
