import 'dart:async';

import 'package:codenect_project/services/connection_status.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

/// Runs before every test file.
///
/// The game's Google Fonts are bundled in assets/google_fonts (for offline
/// play). Loading them up front keeps a font from arriving in the middle of
/// a test and changing the size of text between layout and paint. Tests
/// never download fonts, and never check the real internet connection.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  const weights = [
    FontWeight.w400,
    FontWeight.w500,
    FontWeight.w600,
    FontWeight.w700,
    FontWeight.w800,
    FontWeight.w900,
  ];
  GoogleFonts.pressStart2p();
  for (final weight in weights) {
    GoogleFonts.inter(fontWeight: weight);
    GoogleFonts.jetBrainsMono(fontWeight: weight);
  }
  try {
    await GoogleFonts.pendingFonts();
  } on Object catch (error) {
    debugPrint('Test fonts: $error');
  }
  // Tests never touch the network: a failed Firebase call in a test means
  // "offline".
  ConnectionStatus.instance.probe = () async => false;
  await testMain();
}
