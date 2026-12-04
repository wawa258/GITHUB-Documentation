import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PixelWordmark extends StatelessWidget {
  const PixelWordmark({super.key, this.size = 40});

  final double size;

  static const _warm = [
    Color(0xFFFFF1B8),
    Color(0xFFFFC233),
    Color(0xFFEE7A2A),
    Color(0xFFA8301F),
  ];
  static const _green = [
    Color(0xFFF4FFD2),
    Color(0xFF8FD43A),
    Color(0xFF4C9A2A),
    Color(0xFF245A17),
  ];
  static const _ink = Color(0xFF0D0620);
  static const _extrusion = Color(0xFF2A1668);

  TextStyle _pixel(Color color) =>
      GoogleFonts.pressStart2p(fontSize: size, color: color, height: 1.2);

  Widget _row(Color? flat) {
    Widget word(String text, List<Color> colors) {
      final label = Text(text, style: _pixel(flat ?? Colors.white));
      if (flat != null) return label;
      return ShaderMask(
        blendMode: BlendMode.srcIn,
        shaderCallback: (bounds) => LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
        ).createShader(bounds),
        child: label,
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [word('CODE', _warm), word('NECT', _green)],
    );
  }

  @override
  Widget build(BuildContext context) {
    final unit = size / 20;
    final layers = <Widget>[
      Transform.translate(
        offset: Offset(unit * 1.8, unit * 1.8),
        child: _row(_ink),
      ),
    ];
    for (var index = 6; index >= 1; index--) {
      layers.add(
        Transform.translate(
          offset: Offset(unit * index * 0.5, unit * index * 0.5),
          child: _row(index.isEven ? _extrusion : const Color(0xFF4B2A9C)),
        ),
      );
    }
    layers.add(_row(null));
    return Stack(clipBehavior: Clip.none, children: layers);
  }
}
