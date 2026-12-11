import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../create_player_screen.dart' show px;
import 'animated_codenect_background.dart';

const _ink = Color(0xFF0D0620);
const _gold = Color(0xFFFFC933);
const _lav = Color(0xFFC6ADFF);
const _line = Color(0xFF4A3278);
const _lineHi = Color(0xFF8F6BFF);
const _panel = Color(0xFF24145C);
const _row = Color(0xFF2F1B50);
const _red = Color(0xFFFF7A7A);

/// The same stage, background and frame as the lobby pages. On a phone it is
/// the 844 x 390 landscape stage; in a wide browser window it grows to fill
/// the window instead of leaving empty bars, so text stays readable.
class CodenectStage extends StatelessWidget {
  const CodenectStage({super.key, required this.children});

  final List<Widget> children;

  /// The largest zoom used in a big browser window.
  static const maxScale = 1.2;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _ink,
    body: LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth.isFinite ? box.maxWidth : 844.0;
        final height = box.maxHeight.isFinite ? box.maxHeight : 390.0;
        final scale = math.min(maxScale, math.min(width / 844, height / 390));
        return Center(
          child: FittedBox(
            fit: BoxFit.contain,
            child: SizedBox(
              width: math.max(844, width / scale),
              height: math.max(390, height / scale),
              child: Stack(
                children: [
                  const Positioned.fill(child: AnimatedCodenectBackground()),
                  const Positioned.fill(
                    child: ColoredBox(color: Color(0x520D0620)),
                  ),
                  ...children,
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}

Widget stageCard({required Widget child, EdgeInsets? padding}) => Container(
  decoration: BoxDecoration(
    color: _panel.withValues(alpha: .94),
    border: Border.all(color: _line, width: 1.5),
  ),
  padding: padding ?? const EdgeInsets.all(14),
  child: child,
);

Widget stageButton(
  String label, {
  required VoidCallback? onPressed,
  IconData? icon,
  bool primary = false,
  bool danger = false,
  Key? key,
  double height = 34,
}) => SizedBox(
  height: height,
  child: Material(
    color: primary ? _gold : _row,
    child: InkWell(
      key: key,
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          border: Border.all(
            color: danger ? _red : (primary ? _gold : _lineHi),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 15,
                color: primary ? _ink : (danger ? _red : _lav),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label.toUpperCase(),
              style: px(6.5, primary ? _ink : (danger ? _red : Colors.white)),
            ),
          ],
        ),
      ),
    ),
  ),
);
