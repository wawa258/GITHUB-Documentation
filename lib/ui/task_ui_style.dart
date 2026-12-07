import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Colors taken from the task screen designs in
/// `assets/images/new ui for tasks/`.
abstract final class TaskUiColors {
  static const background = Color(0xFF10091F);
  static const outer = Color(0xFF171717);
  static const frame = Color(0xFF326795);
  static const editor = Color(0xFF0E0624);
  static const editorHeader = Color(0xFF1A0B3D);
  static const box = Color(0xFF150A33);
  static const border = Color(0xFF352259);
  static const chipBorder = Color(0xFF594079);
  static const footerBorder = Color(0xFF28174F);
  static const yellow = Color(0xFFFFD23F);
  static const yellowBorder = Color(0xFF9B7929);
  static const onYellow = Color(0xFF160D24);
  static const text = Color(0xFFFFF7EE);
  static const lavender = Color(0xFFBCA6F4);
  static const blue = Color(0xFF7CBAFF);
  static const string = Color(0xFFA3D4A3);
  static const green = Color(0xFF8BE6B0);
  static const terminalGreen = Color(0xFF35E897);
  static const red = Color(0xFFFF6B81);
}

/// Monospace style used for code and labels. Ligatures are turned off so
/// operators such as `==` and `++` read exactly as typed.
TextStyle taskMono(
  double size,
  Color color, {
  FontWeight weight = FontWeight.w400,
  double? height,
  double? spacing,
}) => GoogleFonts.jetBrainsMono(
  fontSize: size,
  color: color,
  fontWeight: weight,
  height: height,
  letterSpacing: spacing,
  fontFeatures: const [
    FontFeature.disable('liga'),
    FontFeature.disable('calt'),
  ],
).copyWith(fontFamilyFallback: const ['JetBrains Mono', 'monospace']);

/// Sans-serif body text (instructions, descriptions).
TextStyle taskBody(double size, Color color, {double height = 1.45}) =>
    GoogleFonts.inter(fontSize: size, color: color, height: height);

/// Pixel font used for screen titles and the CODENECT wordmark.
TextStyle taskPixel(double size, Color color) =>
    GoogleFonts.pressStart2p(fontSize: size, color: color, height: 1.25);
